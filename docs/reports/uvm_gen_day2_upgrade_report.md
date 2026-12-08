# `uvm_gen` Upgrade Report — New Features, Bug Fixes & Verification Steps

> **Branch / Scope:** Day 2 (`KMA/tooling/day2-uvm-gen-sva-and-tests`)  
> **Goal:** Upgrade `scripts/uvm_gen` from an IP-only boilerplate generator into an **integration-ready** generator supporting subsystem/top-level verification (`SB_TX_TOP`, `MB_TX_TOP`, CDC blocks, and vertical reuse), backed by automated `pytest` verification and QuestaSim `vlog`/`vopt` checks.  
> **Backwards Compatibility:** 100% — all existing single-agent and multi-agent XML specs continue to work without any required edits.

---

## 1. New Features Added (With Usage Examples)

### Feature 1 — Standardized SVA Bind Module Generation (`sva/<name>_sva.sv`)
Both **single-agent** and **multi-agent** environments now automatically generate a clean SystemVerilog Assertions module under `sva/<name>_sva.sv`, bind it to the DUT in `tb/tb_top.sv`, compile it in `sim/compile.f` and `sim/run.do`, and report assertion coverage in `sim/run.do`.

* **Why it helps in integration:** Using IEEE 1800 `bind <DUT_MODULE> <name>_sva` attaches assertions to the DUT without modifying RTL. When that IP is later instantiated inside `SB_TX_TOP` or `PHY_TOP`, the exact same SVA module keeps checking internal interfaces automatically (**vertical reuse**).
* **XML Usage (optional — enabled by default):**
  ```xml
  <!-- Optional explicit reset polarity (auto-detected from port names if omitted) -->
  <reset name="wr_rst_n" active_low="true"/>

  <env>
    <has_scoreboard>true</has_scoreboard>
    <has_coverage>true</has_coverage>
    <has_sva>true</has_sva>   <!-- default is true; set false to omit sva/ -->
  </env>
  ```
* **Generated `sva/pe_sbtx_sva.sv` (excerpt):**
  ```systemverilog
  `timescale 1ns/1ps
  module pe_sbtx_sva #(
    parameter DATA_WIDTH = 64
  ) (
    input logic CLK,
    input logic RST_n,
    ...
    input logic FIFO_WR
  );
    default clocking cb @(posedge CLK);
    endclocking

    default disable iff (!RST_n);

    property p_no_x_on_FIFO_WR;
      !$isunknown(FIFO_WR);
    endproperty
    a_no_x_on_FIFO_WR: assert property (p_no_x_on_FIFO_WR)
      else $error("[PE_SBTX_SVA] Unknown (X/Z) detected on 'FIFO_WR'");
    c_valid_FIFO_WR: cover property (!$isunknown(FIFO_WR));
  endmodule : pe_sbtx_sva
  ```
* **Generated `bind` in `tb/tb_top.sv`:**
  ```systemverilog
  bind Priority_Encoder_SBTX pe_sbtx_sva #(
    .DATA_WIDTH(DATA_WIDTH)
  ) u_pe_sbtx_sva (
    .CLK(CLK),
    .RST_n(RST_n),
    ...
  );
  ```
* **Generated `sim/run.do` addition:**
  ```tcl
  coverage report -assert -summary
  coverage report -output coverage_detailed_report.txt -append -details -assert
  ```

---

### Feature 2 — Multi-Clock Domain Support (`<clocks>` + Per-Agent `@clock`)
Multi-agent environments now support multiple independent clock domains with configurable periods — essential for `SB_TX_TOP`, `MB_TX_TOP`, `Async_FIFO`, and `PHY_TOP`.

* **XML Usage (`scripts/uvm_gen/examples/dual_clk_integration_spec.xml`):**
  ```xml
  <clocks>
    <clock name="wr_clk" period="10"/>
    <clock name="rd_clk" period="4"/>
  </clocks>

  <agents count="2">
    <agent name="WR" interface="wr" mode="active" clock="wr_clk"/>
    <agent name="RD" interface="rd" mode="active" clock="rd_clk"/>
  </agents>

  <dut>
    <module_name>Async_Bridge_Top</module_name>
    <port dut_port="wr_clk" signal="wr_clk"/>
    <port dut_port="rd_clk" signal="rd_clk"/>
    ...
  </dut>
  ```
* **What it generates automatically:**
  * Independent clock generators in `tb/tb_top.sv`:
    ```systemverilog
    bit wr_clk;
    bit rd_clk;

    initial begin
      wr_clk = 0;
      forever #5 wr_clk = ~wr_clk;
    end
    initial begin
      rd_clk = 0;
      forever #2 rd_clk = ~rd_clk;
    end
    ```
  * Clock-domain-aware interfaces (`cdc_bridge_wr_if` uses `wr_clk`, `cdc_bridge_rd_if` uses `rd_clk`; if two agents in *different* clock domains share the same interface type, the interface cleanly uses `input wire logic clk` and `tb_top.sv` wires `.clk(clk_a)` / `.clk(clk_b)`).
  * Multi-clock wave groups in `sim/dump.do` (`/tb_top/wr_clk`, `/tb_top/rd_clk`).
  * Fail-fast validation rejecting `<clock>` + `<clocks>` together, non-positive `@period`, duplicate clock names, or unknown agent `@clock`.

---

### Feature 3 — Direct Shared Repository RTL Paths (`<rtl_dir>` + `<incdir>`)
Instead of copying RTL files into a local `RTL/` folder inside every testbench (which drifts out of sync whenever someone fixes an RTL bug), `<dut>` can now point straight to the shared `rtl/` directory.

* **XML Usage:**
  ```xml
  <dut>
    <module_name>Async_Bridge_Top</module_name>
    <rtl_dir>../../../../rtl/sb/tx</rtl_dir>
    <incdir>../../../../rtl/pkg</incdir>
    <rtl_file>../../../../rtl/pkg/Universal_pkg.sv</rtl_file>
    <rtl_file>Async_Bridge_Top.sv</rtl_file>
    ...
  </dut>
  ```
* **Generated `sim/compile.f`:**
  ```text
  +incdir+..
  +incdir+../../../../rtl/sb/tx
  +incdir+../../../../rtl/pkg

  ../../../../rtl/pkg/Universal_pkg.sv
  ../../../../rtl/sb/tx/Async_Bridge_Top.sv
  ```
* **Clean folder behavior:** When `<rtl_dir>` points outside `../RTL`, `generate_uvm.py` automatically skips creating an empty local `RTL/README.md` folder. When `<rtl_dir>` is omitted, the legacy `../RTL` behavior is preserved unchanged.

---

### Feature 4 — Automated `pytest` Regression Suite (`scripts/uvm_gen/tests/test_uvm_gen.py`)
Added 5 comprehensive unit & integration tests wired automatically into GitHub Actions CI (`pytest scripts -v`), covering:
1. Full generation of all 5 XML examples (`mem`, `demux`, `byte_mapper`, `pe_sbtx`, `dual_clk_integration`) + `regress.py --dry-run` validation of every generated `sim/regress_list.json`.
2. Parameterless single-agent environments + `<has_sva>false</has_sva>`.
3. Multi-clock `<clocks>` + `<rtl_dir>` + `<incdir>` + CLI local `RTL/` skip.
4. Shared interface reused across two different clock domains + active-high `<reset active_low="false"/>`.
5. Fail-fast `SpecError` validation for invalid XML configs.

---

## 2. Bugs Fixed & Refactoring Improvements

### Bug Fix 1 — Parameterless Single-Agent `tb_top.sv` Emitted Invalid Empty `#()`
* **Error Before:** In `templates/tb/tb_top.sv.j2`, `#(...)` was emitted unconditionally. Whenever a single-agent XML had **no `<parameters>`**, the generated `tb_top.sv` produced illegal/broken SystemVerilog syntax:
  ```systemverilog
  // BEFORE (compile error in QuestaSim when <parameters> is empty!)
  plain_ip_if #() plain_ip_if_inst (.clk(clk));
  Plain_DUT #(
  ) dut ( ... );
  uvm_config_db#(virtual plain_ip_if#())::set(...);
  ```
* **Fix After:** Guarded every `#(...)` in `templates/tb/tb_top.sv.j2` with `{% if spec.parameters %}...{% endif %}`:
  ```systemverilog
  // AFTER (compiles cleanly with or without parameters)
  plain_ip_if plain_ip_if_inst (.clk(clk));
  Plain_DUT dut ( ... );
  uvm_config_db#(virtual plain_ip_if)::set(...);
  ```

### Bug Fix 2 — Timescale Precision Truncated Fractional Half-Periods
* **Error Before:** Both `tb_top.sv.j2` templates used `` `timescale 1ns/1ns `` and hardcoded `#1` clock toggles. An odd clock period like `period="5"` (`#2.5` half-period) would silently round to `#3` (6 ns period instead of 5 ns!).
* **Fix After:** Upgraded `tb_top.sv.j2` and `sva.sv.j2` to `` `timescale 1ns/1ps `` and computed exact half-periods via `ClockSpec.half_period` (`period="10"` → `#5`, `period="5"` → `#2.5`, default `period="2"` → `#1`).

### Refactoring 1 — Unified Render Pipeline in `renderer.py` & Precomputed `SvaPortSpec`
* **Problem Before:** `render_spec()` (single-agent) and `render_multi_spec()` (multi-agent) duplicated Jinja2 environment creation, directory creation, file writing, and runner-asset copying. Putting SVA port/reset resolution directly inside `.j2` templates would have duplicated complex logic across two templates and risked silent template bugs.
* **Fix After:**
  * Extracted shared `_write_rendered_jobs()` and `_single_render_jobs()` / `_multi_render_jobs()` in `scripts/uvm_gen/uvm_gen/renderer.py`.
  * Computed typed `SvaPortSpec`, `ClockSpec`, and `ResetSpec` dataclasses in Python (`model.py` / `multi_model.py`) so **one** clean template (`templates/sva/sva.sv.j2`) serves both single-agent and multi-agent environments with `StrictUndefined` enabled.

### Refactoring 2 — Deduplicated XML Parsing Helpers
* **Problem Before:** Boolean flag parsing (`<has_scoreboard>`, `<has_subscriber>`) was copy-pasted inside `_parse_single()`, while `<rtl_file>` parsing existed only in `multi_parser.py`.
* **Fix After:** Extracted shared `parse_clock_node()`, `parse_reset_node()`, and `parse_dut_paths()` in `xml_parser.py` and reused `parse_bool()` cleanly across both single-agent and multi-agent parsers.

---

## 3. Step-by-Step Guide to Test Every New Feature Yourself

Run these commands from the repository root (`d:\University\Digital_Verification\UCIe_GP\git\ucie-phy-dv`) in **PowerShell**:

### Test 1 — Generate Multi-Agent `pe_sbtx` With SVA Bind & Inspect Generated Files
```powershell
python scripts/uvm_gen/generate_uvm.py --config scripts/uvm_gen/examples/pe_sbtx_spec.xml --out-dir scripts/uvm_gen/generated --force
Get-Content scripts/uvm_gen/generated/pe_sbtx/sva/pe_sbtx_sva.sv
Get-Content scripts/uvm_gen/generated/pe_sbtx/tb/tb_top.sv
```
**What to verify:**
* `sva/pe_sbtx_sva.sv` has `default clocking cb @(posedge CLK);`, `default disable iff (!RST_n);`, and starter X-check assertion/cover.
* `tb/tb_top.sv` has `bind Priority_Encoder_SBTX pe_sbtx_sva #(.DATA_WIDTH(DATA_WIDTH)) u_pe_sbtx_sva (...)`.
* `git status` stays completely clean because `scripts/uvm_gen/generated/` is ignored by `.gitignore`!

### Test 2 — Compile & Elaborate `pe_sbtx` + Real RTL + SVA Bind in QuestaSim
```powershell
Copy-Item rtl/pkg/Universal_pkg.sv scripts/uvm_gen/generated/pe_sbtx/RTL/
Copy-Item rtl/sb/tx/Priority_Encoder_SBTX.sv scripts/uvm_gen/generated/pe_sbtx/RTL/
Push-Location scripts/uvm_gen/generated/pe_sbtx/sim
vlib work
vlog -sv -f compile.f
vopt +acc tb_top -o tb_top_opt
Pop-Location
```
**What to verify:**
* `vlog` reports `Errors: 0, Warnings: 0` and lists `-- Compiling module pe_sbtx_sva`.
* `vopt` lists `-- Loading module Priority_Encoder_SBTX` and `-- Loading module pe_sbtx_sva` with `Errors: 0`.

### Test 3 — Test Multi-Clock Domains (`<clocks>`) + Direct Repo RTL Paths (`<rtl_dir>`)
```powershell
python scripts/uvm_gen/generate_uvm.py --config scripts/uvm_gen/examples/dual_clk_integration_spec.xml --out-dir scripts/uvm_gen/generated --force
Test-Path scripts/uvm_gen/generated/cdc_bridge/RTL
Get-Content scripts/uvm_gen/generated/cdc_bridge/tb/tb_top.sv
Get-Content scripts/uvm_gen/generated/cdc_bridge/sim/compile.f
Get-Content scripts/uvm_gen/generated/cdc_bridge/sim/dump.do
```
**What to verify:**
* `Test-Path .../RTL` returns `False` (no redundant local `RTL/` folder created!).
* `tb_top.sv` generates both `#5 wr_clk = ~wr_clk;` and `#2 rd_clk = ~rd_clk;`.
* `compile.f` has `+incdir+../../../../rtl/sb/tx`, `+incdir+../../../../rtl/pkg`, and `../sva/cdc_bridge_sva.sv`.
* `dump.do` adds both `/tb_top/wr_clk` and `/tb_top/rd_clk`.

### Test 4 — Validate Generated `regress_list.json` With `regress.py --dry-run`
```powershell
python scripts/uvm_regression_runner/regress.py --config scripts/uvm_gen/generated/pe_sbtx/sim/regress_list.json --dry-run
python scripts/uvm_regression_runner/regress.py --config scripts/uvm_gen/generated/cdc_bridge/sim/regress_list.json --dry-run
```
**What to verify:** Both print `Dry-run validated ... (1 job(s))` with exit code `0`.

### Test 5 — Run the Automated Test Suite (Same Checks CI Runs!)
If `pytest` is installed locally (`pip install pytest`):
```powershell
pytest scripts -v
```
Or using plain Python (no `pytest` install needed):
```powershell
python -c "import pathlib, tempfile, sys; sys.path.insert(0, 'scripts/uvm_gen/tests'); import test_uvm_gen as t; [getattr(t, fn)(pathlib.Path(tempfile.mkdtemp())) for fn in ['test_all_example_specs_render_with_sva_and_valid_regress_json', 'test_single_agent_without_parameters_or_sva_has_no_empty_param_list', 'test_multi_clock_direct_rtl_dir_and_cli_skip_local_rtl_folder', 'test_shared_interface_across_multiple_clock_domains', 'test_validation_errors_fail_fast']]; print('ALL 5 uvm_gen TESTS PASSED!')"
```

### Test 6 — Confirm Repo Hygiene Is Still 100% Clean After Running All Tests
```powershell
python scripts/ci/check_repo_hygiene.py
git status
```
**What to verify:** `Hygiene check passed` and none of the files generated under `scripts/uvm_gen/generated/` appear in `git status`.
