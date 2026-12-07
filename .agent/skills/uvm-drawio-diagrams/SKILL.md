---
name: uvm-drawio-diagrams
description: Create and edit native draw.io (.drawio) diagrams for UVM (Universal Verification Methodology) architectures, testbenches, TLM connections, RAL models, phase flows, and sequence handshakes using jgraph/drawio-mcp XML and Mermaid conventions. Use whenever the user asks to draw, edit, update, refactor, or export a UVM testbench block diagram, agent/env/scoreboard hierarchy, TLM port wiring, register model diagram, sequence flow, or SystemVerilog verification diagram in draw.io.
---

# UVM Draw.io Diagrams

Create, edit, validate, and export native draw.io (`.drawio`) diagrams for SystemVerilog and UVM verification architectures in Google Antigravity, following `jgraph/drawio-mcp` XML and Mermaid conventions.

## When to Use

- Creating a new UVM testbench architecture, TLM wiring, RAL subsystem, phase flow, or sequence handshake diagram.
- Editing or updating an existing `.drawio` file (adding/removing agents, rewiring TLM ports, inserting RAL blocks, renaming signals, or fixing overlaps).
- Generating diagrams directly from SystemVerilog/UVM source files in the current workspace.
- Exporting `.drawio` diagrams to browser links (`app.diagrams.net`) or `.drawio.png` / `.drawio.svg` / `.drawio.pdf` via draw.io Desktop CLI.

## Workflow A: Creating a New Diagram

### Step 1: Choose the Authoring Format

1. **Draw.io Native XML (`mxGraphModel`)** - Default for all structural and hierarchical UVM diagrams:
   - UVM testbench block diagrams (`tb_top`, `uvm_test`, `uvm_env`, active/passive `uvm_agent`, scoreboard, coverage, RAL, virtual interfaces, DUT).
   - TLM port/export/FIFO fan-out diagrams.
   - Multi-agent SoC verification environments requiring custom colors and exact geometry.

2. **Mermaid (convertible to native draw.io shapes)** - Preferred for behavioral and relational diagrams:
   - Driver-sequencer handshakes and virtual sequence flows (`sequenceDiagram`).
   - UVM class inheritance and factory override trees (`classDiagram`).
   - UVM phase execution and objection lifecycles (`flowchart TD` with ELK layout when complex).
   - Protocol or bus transaction FSMs (`stateDiagram-v2`).

### Step 2: Load References

Read these bundled references on demand before generating complex XML:

- `references/drawio-xml-guide.md` - `mxGraphModel` structure, swimlane parenting, orthogonal routing, and XML rules.
- `references/uvm-diagram-patterns.md` - UVM role color palette, TLM connector semantics, and verified XML/Mermaid templates.

### Step 3: Extract UVM Topology and Author the Diagram

When reading workspace RTL/UVM files, map:

1. **Hierarchy:** `tb_top`, DUT instance(s), interface(s), `uvm_test`, `uvm_env`, sub-environments, active vs. passive agents, scoreboards, reference models, coverage collectors, and RAL blocks.
2. **TLM Connections:** `seq_item_port` <-> `seq_item_export`, `uvm_analysis_port` -> `uvm_tlm_analysis_fifo` / `uvm_analysis_imp`, and RAL adapter/predictor links.
3. **Layout Conventions:** Place `uvm_test` / `uvm_env` at the top, active agents on the left, RAL/scoreboard/coverage in the center, passive agents on the right, virtual interface bars below the environment, and the DUT centered at the bottom.
4. Write the `.drawio` XML file (no XML comments, unique IDs, escaped `&`, `<`, `>`, `"` in attributes, explicit `<mxGeometry relative="1" as="geometry" />` on every edge).

### Step 4: Validate and Deliver

Run the bundled CLI tool (check `--help` first if needed):

```bash
python scripts/drawio_tool.py validate path/to/diagram.drawio
python scripts/drawio_tool.py url path/to/diagram.drawio
```

For local image/PDF export with embedded editable XML (requires draw.io Desktop):

```bash
drawio -x -f png -e -b 10 -o diagram.drawio.png diagram.drawio
drawio -x -f svg -e -b 10 -o diagram.drawio.svg diagram.drawio
drawio -x -f pdf -e -b 10 -o diagram.drawio.pdf diagram.drawio
```

## Workflow B: Editing an Existing `.drawio` Diagram

Use this workflow whenever the user asks to modify an existing `.drawio`, `.drawio.xml`, `.drawio.png`, or `.drawio.svg` file.

### Step 1: Inspect and Unpack If Needed

1. If the input is an embedded image (`.drawio.png`, `.drawio.svg`, `.drawio.pdf`), extract its editable XML first using draw.io Desktop CLI:
   ```bash
   drawio -x -f xml -o diagram.drawio diagram.drawio.png
   ```
2. Check whether `<diagram>` contains plain `<mxGraphModel>` XML or a compressed base64 string (the default when saved from draw.io Desktop/Web).
3. If compressed, run `unpack` to convert it in place (or to a new file) into human-readable, uncompressed `.drawio` XML (draw.io opens uncompressed `.drawio` files natively):
   ```bash
   python scripts/drawio_tool.py unpack path/to/diagram.drawio
   ```

### Step 2: Make Surgical Edits

1. **Preserve untouched elements:** Keep existing `<diagram>` tabs, cell `id` values, coordinates, styles, and colors for every block the user did not ask to change.
2. **Respect container coordinates:** When adding a child inside an existing `swimlane` (such as adding a new monitor inside `agent_apb` or a new block inside `uvm_env`), set `parent="<container_id>"` and expand the container's `width` or `height` if needed so children stay strictly inside bounds.
3. **Maintain referential integrity:**
   - When deleting a vertex, also delete or re-route every edge whose `source` or `target` referenced that cell ID.
   - When adding a new cell, pick a descriptive, unused `id` (never reuse an existing ID).
   - For cross-container edges, set `parent="1"`; for intra-container edges, set `parent` to the shared container.
4. **Keep visual style consistent:** Match the existing file's color palette and font sizing, or apply `references/uvm-diagram-patterns.md` if the user asks to restyle the diagram.

### Step 3: Validate After Editing

Always run validation after modifying an existing `.drawio` file to catch broken XML, duplicate IDs, dangling edges, out-of-bounds children, or sibling box overlaps:

```bash
python scripts/drawio_tool.py validate path/to/diagram.drawio
```

If the user originally provided a `.drawio.png` or `.drawio.svg`, re-export it with `-e` so the edited XML stays embedded.

## Gotchas

- **Never include XML comments** (`<!-- ... -->`) in draw.io XML.
- **Never self-close edge cells.** Every `edge="1"` `<mxCell>` requires `<mxGeometry relative="1" as="geometry" />`.
- **Escape SystemVerilog generics and operators.** Parameterized types like `uvm_driver#(axi_tx)` or `A & B` inside XML attributes must escape `&` -> `&amp;`, `<` -> `&lt;`, `>` -> `&gt;`, `"` -> `&quot;` (use `&lt;br&gt;` for line breaks when `html=1`).
- **Keep `id="0"` and `id="1"` intact.** Cell `0` is the root, cell `1` has `parent="0"`.
- **Multi-page `.drawio` files:** Only edit the `<diagram name="...">` tab the user specifies; leave other pages untouched.
- **Mermaid node IDs:** Avoid `::` or `#()` in raw IDs; put SystemVerilog type names inside quoted labels.

## Project Conventions (UCIe PHY DV)

Apply these preferences by default when creating or refactoring diagrams in this repository:

- **UVM Component Labels:** Keep boxes concise with only the component name, `ACTIVE` / `PASSIVE` mode tag, and `vseq` / `vseqr` — omit verbose prose descriptions inside component boxes.
- **Strict Output-Only Monitors & TLM-Chained Passive IPs:** In UVM architecture diagrams, monitors sample **only** DUT outputs from their virtual interface (never DUT inputs). Passive IP environments receive **all** DUT inputs via TLM from upstream driving monitors or active sequencers (merged via a `tlm_assembler` into the IP scoreboard/subscriber).
- **Hardware Block Diagrams:** Arrange blocks left-to-right in signal-driving order, label every wire with its RTL signal name and bit width (e.g., `[63:0]`, `[1:0]`, `[1]`), and enforce zero parallel wire overlaps or block crossings (use dedicated routing tracks and `jumpStyle=arc`).
- **Full-Tint Domain Containers:** Use full-fill containers (`rounded=1;whiteSpace=wrap;html=1;container=1;collapsible=0;verticalAlign=top;align=center;spacingTop=10;`) with the domain heading at the top instead of `swimlane` divider bars with white interiors.
- **Wire Label Placement:** Place horizontal wire labels directly **above** the arrow (`<mxPoint y="-11" as="offset" />`) with `labelBackgroundColor=none;` so the wire never runs behind the text; offset vertical wire labels neatly beside the line.
