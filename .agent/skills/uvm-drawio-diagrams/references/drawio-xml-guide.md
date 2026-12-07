# Draw.io XML & URL Generation Guide

Distilled from `jgraph/drawio-mcp` (`shared/xml-reference.md`, `plugins/antigravity`, and `project-instructions`).

## 1. Minimal Valid `.drawio` Wrapper

```xml
<mxfile host="app.diagrams.net" modified="2026-01-01T00:00:00.000Z" agent="uvm-drawio-diagrams" version="24.0.0">
  <diagram id="uvm_arch" name="UVM Architecture">
    <mxGraphModel dx="1200" dy="800" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1169" pageHeight="827" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

## 2. Core Cell Patterns

### Standard Block (Vertex)

```xml
<mxCell id="drv_0" value="&lt;b&gt;uvm_driver&lt;/b&gt;&lt;br&gt;&lt;font style=&quot;font-size:10px&quot;&gt;axi_driver&lt;/font&gt;" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#e3f2fd;strokeColor=#1565c0;fontSize=12;" vertex="1" parent="agent_act">
  <mxGeometry x="20" y="135" width="140" height="45" as="geometry" />
</mxCell>
```

### Hierarchical Container (Swimlane)

Use `swimlane` for UVM scopes (`tb_top`, `uvm_test`, `uvm_env`, `uvm_agent`, `uvm_reg_block`):

```xml
<mxCell id="agent_act" value="Active Agent (axi_agent)" style="swimlane;whiteSpace=wrap;html=1;startSize=28;rounded=1;fillColor=#f5f5f5;strokeColor=#616161;fontColor=#212121;fontStyle=1;container=1;collapsible=0;" vertex="1" parent="uvm_env">
  <mxGeometry x="20" y="115" width="380" height="210" as="geometry" />
</mxCell>
```

Container sizing rules:

- Leave at least `startSize + 15px` top padding before the first child row.
- Leave 20px left, right, and bottom inner margins.
- Child coordinates (`x`, `y`) are relative to the container's top-left corner.
- Order container `<mxCell>` elements BEFORE their children in XML so draw.io paints containers behind children.

### Orthogonal Connector (Edge)

```xml
<mxCell id="edge_seq_drv" value="seq_item_port" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;endArrow=classic;startArrow=classic;strokeColor=#ef6c00;strokeWidth=1.5;fontSize=10;labelBackgroundColor=#ffffff;" edge="1" parent="agent_act" source="seqr_0" target="drv_0">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
```

Edge placement rules:

- Same container for `source` and `target` -> set `parent` to that container.
- Different containers -> set `parent="1"`.
- Set explicit `exitX`, `exitY`, `entryX`, `entryY` (`0` to `1`) whenever multiple edges attach to one block.
- Add `labelBackgroundColor=#ffffff;` on edges crossing borders for readability.

### TLM Port Anchors

- **TLM Port (Square):** `shape=rectangle;fillColor=#1a73e8;strokeColor=#0d47a1;html=1;` (12x12)
- **TLM Export / Imp (Circle):** `ellipse;fillColor=#2e7d32;strokeColor=#1b5e20;html=1;` (12x12)
- **Analysis Port (Diamond):** `rhombus;fillColor=#e65100;strokeColor=#bf360c;html=1;` (14x14)

## 3. Compressed vs. Uncompressed `.drawio` Files

Draw.io saves files in two XML forms:

1. **Uncompressed:** `<diagram id="..." name="..."><mxGraphModel>...</mxGraphModel></diagram>` - directly readable and editable.
2. **Compressed:** `<diagram id="..." name="...">base64(raw_deflate(url_encode(mxGraphModel)))</diagram>` - common when exported from draw.io Desktop/Web. Run `python scripts/drawio_tool.py unpack file.drawio` before editing so the XML is expanded cleanly without losing diagram metadata.

## 4. Browser URL Encoding (`app.diagrams.net`)

- **XML (`#R`):** `url_encode(xml)` -> raw deflate (`wbits=-15`) -> base64 -> URL-encode -> append to `https://app.diagrams.net/?pv=0&grid=0#R`.
- **Mermaid (`#create`):** Same compression, wrapped in JSON `{"type":"mermaid","compressed":true,"data":"<b64>"}` -> URL-encode -> append to `https://app.diagrams.net/?pv=0&grid=0#create=`.

Run `python scripts/drawio_tool.py url file.drawio` instead of encoding manually.
