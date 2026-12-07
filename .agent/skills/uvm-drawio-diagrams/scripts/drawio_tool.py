#!/usr/bin/env python3
"""CLI helper for creating, unpacking, validating, and sharing .drawio diagrams.

Subcommands:
    unpack   Decompress compressed <diagram> tabs into editable XML.
    validate Check XML well-formedness, IDs, edges, containment, and overlaps.
    url      Generate a clickable app.diagrams.net #R or #create URL.
"""

import argparse
import base64
import json
import re
import sys
import urllib.parse
import xml.etree.ElementTree as ET
import zlib
from pathlib import Path


def _decompress_diagram_text(encoded_text: str) -> str:
    raw = base64.b64decode(encoded_text.strip())
    inflated = zlib.decompress(raw, -15)
    return urllib.parse.unquote(inflated.decode("utf-8"))


def unpack_file(src: Path, dst: Path) -> int:
    tree = ET.parse(src)
    root = tree.getroot()
    unpacked_count = 0

    for diag in root.iter("diagram"):
        if diag.find("mxGraphModel") is None and diag.text and diag.text.strip():
            model_xml = _decompress_diagram_text(diag.text)
            model_el = ET.fromstring(model_xml)
            diag.text = None
            diag.append(model_el)
            unpacked_count += 1

    ET.indent(tree, space="  ")
    tree.write(dst, encoding="utf-8", xml_declaration=False)
    print(f"Unpacked {unpacked_count} compressed page(s) -> {dst}")
    return 0


def repair_xml_text(xml_text: str) -> str:
    text = re.sub(r"<!--.*?-->", "", xml_text.strip(), flags=re.DOTALL)
    match = re.search(
        r"(<mxfile\b[^>]*>.*</mxfile>|<mxGraphModel\b[^>]*>.*</mxGraphModel>)",
        text,
        flags=re.DOTALL,
    )
    if match:
        text = match.group(1)

    def _fix_attr(m: re.Match) -> str:
        val = m.group(1).replace("<", "&lt;")
        val = re.sub(
            r"&(?!(?:amp|lt|gt|quot|apos|#[0-9]+|#x[0-9a-fA-F]+);)",
            "&amp;",
            val,
        )
        return f'="{val}"'

    text = re.sub(r'="([^"]*)"', _fix_attr, text)
    text = re.sub(r'(<mxCell\b[^>]*\bid="1"[^>]*\bparent=)"1"', r'\1"0"', text)
    return text


def validate_diagram_xml(xml_text: str) -> list[str]:
    issues: list[str] = []
    root = ET.fromstring(xml_text)

    models = list(root.iter("mxGraphModel"))
    if not models:
        for diag in root.iter("diagram"):
            if diag.text and diag.text.strip():
                models.append(ET.fromstring(_decompress_diagram_text(diag.text)))

    if not models:
        return ["No <mxGraphModel> found in document."]

    for page_idx, model in enumerate(models, start=1):
        cells: dict[str, ET.Element] = {}
        for cell in model.iter("mxCell"):
            cid = cell.attrib.get("id")
            if cid is None:
                issues.append(f"Page {page_idx}: mxCell missing id attribute.")
                continue
            if cid in cells:
                issues.append(f"Page {page_idx}: duplicate mxCell id '{cid}'.")
            cells[cid] = cell

        for cid, cell in cells.items():
            parent = cell.attrib.get("parent")
            if cid != "0" and parent and parent not in cells:
                issues.append(f"Page {page_idx}: cell '{cid}' references missing parent '{parent}'.")
            if cell.attrib.get("edge") == "1":
                if cell.find("mxGeometry") is None:
                    issues.append(f"Page {page_idx}: edge '{cid}' missing <mxGeometry> child.")
                for endpoint in ("source", "target"):
                    ref = cell.attrib.get(endpoint)
                    if ref and ref not in cells:
                        issues.append(f"Page {page_idx}: edge '{cid}' {endpoint}='{ref}' not found.")

        abs_boxes: dict[str, tuple[float, float, float, float]] = {}

        def get_box(cid: str):
            if cid in abs_boxes:
                return abs_boxes[cid]
            cell = cells.get(cid)
            if cell is None or cell.attrib.get("vertex") != "1":
                return None
            geo = cell.find("mxGeometry")
            if geo is None:
                return None
            x = float(geo.attrib.get("x", 0))
            y = float(geo.attrib.get("y", 0))
            w = float(geo.attrib.get("width", 0))
            h = float(geo.attrib.get("height", 0))
            p = cell.attrib.get("parent")
            if p and p not in ("0", "1"):
                pbox = get_box(p)
                if pbox is not None:
                    x += pbox[0]
                    y += pbox[1]
            abs_boxes[cid] = (x, y, x + w, y + h)
            return abs_boxes[cid]

        by_parent: dict[str, list[tuple[str, tuple[float, float, float, float]]]] = {}
        for cid, cell in cells.items():
            if cell.attrib.get("vertex") == "1":
                box = get_box(cid)
                if box is None:
                    continue
                p = cell.attrib.get("parent", "1")
                by_parent.setdefault(p, []).append((cid, box))
                if p not in ("0", "1"):
                    pbox = get_box(p)
                    if pbox and (box[0] < pbox[0] or box[1] < pbox[1] or box[2] > pbox[2] or box[3] > pbox[3]):
                        issues.append(
                            f"Page {page_idx}: child '{cid}' {box} extends outside parent '{p}' {pbox}."
                        )

        for p, items in by_parent.items():
            for i in range(len(items)):
                for j in range(i + 1, len(items)):
                    id1, b1 = items[i]
                    id2, b2 = items[j]
                    if not (b1[2] <= b2[0] or b2[2] <= b1[0] or b1[3] <= b2[1] or b2[3] <= b1[1]):
                        issues.append(f"Page {page_idx}: siblings '{id1}' and '{id2}' overlap inside '{p}'.")

    return issues


def build_drawio_url(content: str, diagram_type: str = "xml") -> str:
    if diagram_type == "xml":
        content = repair_xml_text(content)
        issues = validate_diagram_xml(content)
        if issues:
            raise ValueError("Validation failed:\n  - " + "\n  - ".join(issues))

    encoded = urllib.parse.quote(content, safe="")
    compressor = zlib.compressobj(9, zlib.DEFLATED, -15)
    raw_deflate = compressor.compress(encoded.encode("utf-8")) + compressor.flush()
    b64 = base64.b64encode(raw_deflate).decode("ascii")

    if diagram_type == "xml":
        return f"https://app.diagrams.net/?pv=0&grid=0#R{urllib.parse.quote(b64, safe='')}"

    payload = json.dumps({"type": diagram_type, "compressed": True, "data": b64})
    return f"https://app.diagrams.net/?pv=0&grid=0#create={urllib.parse.quote(payload, safe='')}"


def main() -> int:
    parser = argparse.ArgumentParser(description="UVM draw.io skill CLI helper.")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_unpack = sub.add_parser("unpack", help="Decompress compressed .drawio pages into plain XML.")
    p_unpack.add_argument("input_file", type=Path)
    p_unpack.add_argument("-o", "--output", type=Path, default=None, help="Output path (defaults to in-place).")

    p_val = sub.add_parser("validate", help="Validate .drawio XML structure, edges, and bounding boxes.")
    p_val.add_argument("input_file", type=Path)

    p_url = sub.add_parser("url", help="Generate a clickable app.diagrams.net URL.")
    p_url.add_argument("input_file", type=Path)
    p_url.add_argument("--type", choices=["xml", "mermaid", "csv"], default=None)

    args = parser.parse_args()

    if args.cmd == "unpack":
        return unpack_file(args.input_file, args.output or args.input_file)

    if args.cmd == "validate":
        raw = args.input_file.read_text(encoding="utf-8")
        issues = validate_diagram_xml(raw)
        if issues:
            print("Validation FAILED:")
            for item in issues:
                print(f"  - {item}")
            return 1
        print(f"OK: {args.input_file} passed structure, edge, containment, and overlap checks.")
        return 0

    if args.cmd == "url":
        raw = args.input_file.read_text(encoding="utf-8")
        dtype = args.type
        if dtype is None:
            ext = args.input_file.suffix.lower()
            dtype = "mermaid" if ext == ".mmd" else "csv" if ext == ".csv" else "xml"
        print(build_drawio_url(raw, dtype))
        return 0

    return 0


if __name__ == "__main__":
    sys.exit(main())
