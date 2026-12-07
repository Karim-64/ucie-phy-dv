# UVM Diagram Patterns & Visual Conventions

Standard color roles, TLM arrow styles, and verified draw.io / Mermaid templates for SystemVerilog UVM verification diagrams.

## 1. UVM Role Color Palette (Calm, Print-Safe)

| UVM Role | Fill | Stroke | Notes |
|---|---|---|---|
| `tb_top` (Top Container) | `#fafafa` | `#424242` | Outer container |
| `uvm_test` | `#f3e5f5` | `#7b1fa2` | Purple tint for test scope |
| `uvm_env` | `#e8f5e9` | `#388e3c` | Light green scope container |
| `uvm_agent` (Active / Passive) | `#f5f5f5` | `#616161` | Neutral container grouping agent components |
| `uvm_sequencer` / `uvm_virtual_sequencer` | `#fff3e0` | `#ef6c00` | Orange for stimulus generation |
| `uvm_driver` | `#e3f2fd` | `#1565c0` | Blue for active pin driving |
| `uvm_monitor` | `#e0f2f1` | `#00695c` | Teal for passive observation |
| `uvm_scoreboard` / Ref Model | `#fce4ec` | `#c2185b` | Rose/pink for checking and prediction |
| `uvm_subscriber` (Coverage) | `#ede7f6` | `#512da8` | Indigo for functional coverage |
| `uvm_reg_block` / RAL | `#fffde7` | `#f9a825` | Amber for register model, adapter, predictor |
| Virtual Interface (`interface`) | `#eceff1` | `#455a64` | Slate horizontal bus bar |
| DUT (RTL Module) | `#ffebee` | `#b71c1c` | Strong crimson border for RTL under test |

## 2. Connector Semantics

| Connection Type | Style Snippet |
|---|---|
| `seq_item_port` <-> `seq_item_export` | `endArrow=classic;startArrow=classic;strokeColor=#ef6c00;strokeWidth=1.5;` |
| `uvm_analysis_port` -> `imp` / `fifo` | `endArrow=block;endFill=1;startArrow=diamondThin;startFill=1;strokeColor=#00695c;strokeWidth=1.5;` |
| Virtual Sequence -> Target Sequencer | `dashed=1;endArrow=open;strokeColor=#7b1fa2;strokeWidth=1.5;` |
| Pin-Level Interface (`vif` <-> DUT) | `endArrow=classic;startArrow=classic;strokeColor=#455a64;strokeWidth=2;` |
| RAL Frontdoor / Mirror Update | `endArrow=classic;strokeColor=#f57f17;strokeWidth=1.5;` |
| RAL Backdoor (HDL Path) | `dashed=1;dashPattern=4 4;endArrow=classic;strokeColor=#f9a825;strokeWidth=1.5;` |

## 3. Verified Template: Standard UVM Testbench Architecture (`.drawio` XML)

```xml
<mxfile host="app.diagrams.net" agent="uvm-drawio-diagrams" version="24.0.0">
  <diagram id="uvm_tb_arch" name="UVM Testbench Architecture">
    <mxGraphModel dx="1200" dy="800" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1100" pageHeight="720" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />
        <mxCell id="tb_top" value="tb_top (Top Module)" style="swimlane;whiteSpace=wrap;html=1;startSize=30;rounded=1;fillColor=#fafafa;strokeColor=#424242;fontStyle=1;container=1;collapsible=0;" vertex="1" parent="1">
          <mxGeometry x="40" y="40" width="960" height="620" as="geometry" />
        </mxCell>
        <mxCell id="uvm_test" value="uvm_test (base_test)" style="swimlane;whiteSpace=wrap;html=1;startSize=30;rounded=1;fillColor=#f3e5f5;strokeColor=#7b1fa2;fontStyle=1;container=1;collapsible=0;" vertex="1" parent="tb_top">
          <mxGeometry x="20" y="50" width="920" height="410" as="geometry" />
        </mxCell>
        <mxCell id="uvm_env" value="uvm_env (dut_env)" style="swimlane;whiteSpace=wrap;html=1;startSize=30;rounded=1;fillColor=#e8f5e9;strokeColor=#388e3c;fontStyle=1;container=1;collapsible=0;" vertex="1" parent="uvm_test">
          <mxGeometry x="20" y="45" width="880" height="345" as="geometry" />
        </mxCell>
        <mxCell id="vseqr" value="&lt;b&gt;uvm_sequencer&lt;/b&gt;&lt;br&gt;virtual_sequencer" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#fff3e0;strokeColor=#ef6c00;fontSize=12;" vertex="1" parent="uvm_env">
          <mxGeometry x="330" y="45" width="220" height="45" as="geometry" />
        </mxCell>
        <mxCell id="agent_act" value="Active Agent (UVM_ACTIVE)" style="swimlane;whiteSpace=wrap;html=1;startSize=28;rounded=1;fillColor=#f5f5f5;strokeColor=#616161;fontStyle=1;container=1;collapsible=0;" vertex="1" parent="uvm_env">
          <mxGeometry x="20" y="115" width="380" height="210" as="geometry" />
        </mxCell>
        <mxCell id="seqr" value="&lt;b&gt;uvm_sequencer&lt;/b&gt;&lt;br&gt;in_sequencer" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#fff3e0;strokeColor=#ef6c00;fontSize=12;" vertex="1" parent="agent_act">
          <mxGeometry x="20" y="45" width="140" height="45" as="geometry" />
        </mxCell>
        <mxCell id="drv" value="&lt;b&gt;uvm_driver&lt;/b&gt;&lt;br&gt;in_driver" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#e3f2fd;strokeColor=#1565c0;fontSize=12;" vertex="1" parent="agent_act">
          <mxGeometry x="20" y="135" width="140" height="45" as="geometry" />
        </mxCell>
        <mxCell id="mon_act" value="&lt;b&gt;uvm_monitor&lt;/b&gt;&lt;br&gt;in_monitor" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#e0f2f1;strokeColor=#00695c;fontSize=12;" vertex="1" parent="agent_act">
          <mxGeometry x="220" y="135" width="140" height="45" as="geometry" />
        </mxCell>
        <mxCell id="scb" value="&lt;b&gt;uvm_scoreboard&lt;/b&gt;&lt;br&gt;dut_scoreboard&lt;br&gt;&lt;i&gt;(Ref Model + Checker)&lt;/i&gt;" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#fce4ec;strokeColor=#c2185b;fontSize=12;" vertex="1" parent="uvm_env">
          <mxGeometry x="440" y="115" width="190" height="90" as="geometry" />
        </mxCell>
        <mxCell id="cov" value="&lt;b&gt;uvm_subscriber&lt;/b&gt;&lt;br&gt;dut_coverage&lt;br&gt;&lt;i&gt;(Covergroups)&lt;/i&gt;" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#ede7f6;strokeColor=#512da8;fontSize=12;" vertex="1" parent="uvm_env">
          <mxGeometry x="440" y="235" width="190" height="90" as="geometry" />
        </mxCell>
        <mxCell id="agent_pas" value="Passive Agent (UVM_PASSIVE)" style="swimlane;whiteSpace=wrap;html=1;startSize=28;rounded=1;fillColor=#f5f5f5;strokeColor=#616161;fontStyle=1;container=1;collapsible=0;" vertex="1" parent="uvm_env">
          <mxGeometry x="660" y="115" width="200" height="210" as="geometry" />
        </mxCell>
        <mxCell id="mon_pas" value="&lt;b&gt;uvm_monitor&lt;/b&gt;&lt;br&gt;out_monitor" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#e0f2f1;strokeColor=#00695c;fontSize=12;" vertex="1" parent="agent_pas">
          <mxGeometry x="30" y="135" width="140" height="45" as="geometry" />
        </mxCell>
        <mxCell id="vif" value="&lt;b&gt;Virtual Interface (dut_if)&lt;/b&gt;  -  Clocking Blocks, Modports, SVA Protocol Assertions" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#eceff1;strokeColor=#455a64;fontSize=12;" vertex="1" parent="tb_top">
          <mxGeometry x="20" y="485" width="920" height="40" as="geometry" />
        </mxCell>
        <mxCell id="dut" value="&lt;b&gt;DUT (RTL Module)&lt;/b&gt;" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#ffebee;strokeColor=#b71c1c;strokeWidth=2;fontSize=14;" vertex="1" parent="tb_top">
          <mxGeometry x="300" y="545" width="360" height="55" as="geometry" />
        </mxCell>
        <mxCell id="e_vseqr_seqr" value="handle" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;dashed=1;endArrow=open;strokeColor=#7b1fa2;strokeWidth=1.5;fontSize=10;labelBackgroundColor=#ffffff;" edge="1" parent="1" source="vseqr" target="seqr">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="e_seqr_drv" value="seq_item_port" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;endArrow=classic;startArrow=classic;strokeColor=#ef6c00;strokeWidth=1.5;fontSize=10;labelBackgroundColor=#ffffff;" edge="1" parent="agent_act" source="seqr" target="drv">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="e_mon_act_scb" value="ap" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;endArrow=block;endFill=1;startArrow=diamondThin;startFill=1;strokeColor=#00695c;strokeWidth=1.5;fontSize=10;labelBackgroundColor=#ffffff;" edge="1" parent="1" source="mon_act" target="scb">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="e_mon_act_cov" value="ap" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;endArrow=block;endFill=1;startArrow=diamondThin;startFill=1;strokeColor=#00695c;strokeWidth=1.5;fontSize=10;labelBackgroundColor=#ffffff;" edge="1" parent="1" source="mon_act" target="cov">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="e_mon_pas_scb" value="ap" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;endArrow=block;endFill=1;startArrow=diamondThin;startFill=1;strokeColor=#00695c;strokeWidth=1.5;fontSize=10;labelBackgroundColor=#ffffff;" edge="1" parent="1" source="mon_pas" target="scb">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="e_drv_vif" value="drive" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;endArrow=classic;strokeColor=#1565c0;strokeWidth=1.5;exitX=0.5;exitY=1;entryX=0.14;entryY=0;fontSize=10;labelBackgroundColor=#ffffff;" edge="1" parent="1" source="drv" target="vif">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="e_vif_mon_act" value="sample" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;endArrow=classic;strokeColor=#00695c;strokeWidth=1.5;exitX=0.35;exitY=0;entryX=0.5;entryY=1;fontSize=10;labelBackgroundColor=#ffffff;" edge="1" parent="1" source="vif" target="mon_act">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="e_vif_mon_pas" value="sample" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;endArrow=classic;strokeColor=#00695c;strokeWidth=1.5;exitX=0.83;exitY=0;entryX=0.5;entryY=1;fontSize=10;labelBackgroundColor=#ffffff;" edge="1" parent="1" source="vif" target="mon_pas">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="e_vif_dut" value="RTL pins" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;endArrow=classic;startArrow=classic;strokeColor=#455a64;strokeWidth=2;fontSize=10;labelBackgroundColor=#ffffff;" edge="1" parent="tb_top" source="vif" target="dut">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

## 4. Verified Template: UVM Driver-Sequencer Handshake (Mermaid)

```mermaid
sequenceDiagram
    participant Seq as uvm_sequence
    participant Seqr as uvm_sequencer
    participant Drv as uvm_driver
    participant DUT as DUT Interface

    Seq->>Seqr: start_item(req)
    Drv->>Seqr: seq_item_port.get_next_item(req)
    Seqr-->>Seq: grant arbitration
    Seq->>Seqr: randomize() and finish_item(req)
    Seqr-->>Drv: return req handle
    Drv->>DUT: drive pin-level transaction
    DUT-->>Drv: response / ready
    Drv->>Seqr: seq_item_port.item_done(rsp)
    Seqr-->>Seq: unblock finish_item()
```

## 5. RAL (Register Abstraction Layer) Block Connections

- `uvm_reg_sequence` -> `uvm_reg_block` (`write()` / `read()` API calls).
- `uvm_reg_map` -> `uvm_reg_adapter` (`reg2bus()` / `bus2reg()`) -> Bus `uvm_sequencer` -> Bus `uvm_driver` -> DUT (Frontdoor).
- Bus `uvm_monitor` (`analysis_port`) -> `uvm_reg_predictor` (`bus_in`) -> `uvm_reg_adapter` -> updates `uvm_reg_block` mirror.
- Optional dashed amber path: `uvm_reg_block` -> DUT RTL registers (`uvm_hdl_deposit` / `uvm_hdl_read` Backdoor).

## 6. Full-Tint Domain Containers & Above-Wire Label Styles (Project Default)

- **LCLK Domain Container:** `rounded=1;whiteSpace=wrap;html=1;container=1;collapsible=0;verticalAlign=top;align=center;spacingTop=10;fillColor=#e8f1fb;strokeColor=#90caf9;strokeWidth=1.5;fontSize=18;fontStyle=1;fontColor=#1565c0;`
- **CDC Boundary Container:** `rounded=1;whiteSpace=wrap;html=1;container=1;collapsible=0;verticalAlign=top;align=center;spacingTop=10;dashed=1;dashPattern=6 4;fillColor=#fff8e6;strokeColor=#ffb74d;strokeWidth=1.5;fontSize=16;fontStyle=1;fontColor=#e65100;`
- **SBCLK Domain Container:** `rounded=1;whiteSpace=wrap;html=1;container=1;collapsible=0;verticalAlign=top;align=center;spacingTop=10;fillColor=#eaf6ec;strokeColor=#a5d6a7;strokeWidth=1.5;fontSize=18;fontStyle=1;fontColor=#2e7d32;`
- **Above-Wire Horizontal Label:** Use `labelBackgroundColor=none;` in edge `style` and `<mxPoint y="-11" as="offset" />` inside `<mxGeometry relative="1" as="geometry">`. For vertical segments, use `align=left;spacingLeft=4;` with `<mxPoint x="4" as="offset" />`.
