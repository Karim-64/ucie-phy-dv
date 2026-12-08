"""Unit tests for repository CI helper scripts."""

from __future__ import annotations

import sys
from pathlib import Path

CI_DIR = Path(__file__).resolve().parents[1]
if str(CI_DIR) not in sys.path:
    sys.path.insert(0, str(CI_DIR))

import check_repo_hygiene as hygiene  # noqa: E402
import run_rtl_lint as rtl_lint  # noqa: E402


def test_hygiene_allows_clean_sources_and_lightweight_summaries() -> None:
    allowed = [
        "rtl/controller/Module_Partner.sv",
        "verification/SB_TX/ip_level/fsm_sbtx/sim/sim_runs/summary.json",
        "verification/SB_TX/ip_level/fsm_sbtx/sim/sim_runs/cov_report.txt",
        "verification/SB_TX/ip_level/fsm_sbtx/sim/sim_runs/summary.md",
        "scripts/uvm_gen/examples/pe_sbtx_spec.xml",
    ]
    for rel_path in allowed:
        assert hygiene.classify_file(rel_path) is None, f"Unexpected violation: {rel_path}"


def test_hygiene_blocks_clutter_and_heavy_sim_outputs() -> None:
    forbidden = [
        "rtl/controller/Module_Partner (5).sv",
        "scripts/uvm_gen/uvm_gen/__pycache__/model.cpython-312.pyc",
        "scripts/uvm_gen/generated/mem/tb/tb_top.sv",
        "verification/SB_TX/ip_level/fsm_sbtx/sim/sim_runs/cov_html/index.html",
        "verification/SB_TX/ip_level/fsm_sbtx/sim/sim_runs/design.bin",
        "verification/SB_TX/ip_level/fsm_sbtx/sim/sim_runs/test_seed101/sim.log",
        "verification/SB_RX/ip_level/up_down_counter/sim/modelsim.ini",
        "verification/SB_RX/ip_level/Sync_fifo_SBRX/~$Sync_FIFO_SBRX_Verification_Plan.xlsx",
        "verification/MB_TX/ip_level/Synchronizer/sim/vsim_stacktrace.vstf",
        "verification/SB_TX/top_level/docs/.$SB_TX_Top_UVM_Architecture.drawio.bkp",
    ]
    for rel_path in forbidden:
        assert hygiene.classify_file(rel_path) is not None, f"Missed violation: {rel_path}"


def test_verilator_parser_extracts_warnings_and_errors(tmp_path: Path) -> None:
    sample_output = (
        "%Warning-LATCH: rtl/sb/tx/fsm.sv:42:9: Latch inferred for signal 'next_state'\n"
        "%Warning-WIDTHEXPAND: rtl/sb/tx/fsm.sv:88:12: Operator ADD expects 8 bits\n"
        "%Error: rtl/sb/tx/broken.sv:10:1: syntax error, unexpected ENDMODULE\n"
        "%Warning-LATCH: rtl/sb/tx/fsm.sv:42:9: Latch inferred for signal 'next_state'\n"
    )
    findings = rtl_lint.parse_verilator_output(
        sample_output, subsystem="SB_TX", repo_root=tmp_path
    )
    assert len(findings) == 3
    codes = {item.code for item in findings}
    assert codes == {"LATCH", "WIDTHEXPAND", "ERROR"}
    summary = rtl_lint.format_markdown_summary(
        [rtl_lint.SubsystemLintResult(name="SB_TX", files_checked=2, findings=findings)],
        verilator_version="Verilator 5.020",
    )
    assert "SB_TX" in summary
    assert "`LATCH`" in summary
