"""Unit tests for scripts/uvm_regression_runner/regress.py."""

from __future__ import annotations

import json
import sys
from pathlib import Path

RUNNER_DIR = Path(__file__).resolve().parents[1]
if str(RUNNER_DIR) not in sys.path:
    sys.path.insert(0, str(RUNNER_DIR))

import regress  # noqa: E402


def test_build_dut_scope_args() -> None:
    assert regress.build_dut_scope_args() == []
    assert regress.build_dut_scope_args(dut_module="FSM_SBTX") == ["-du=work.FSM_SBTX"]
    assert regress.build_dut_scope_args(dut_module="work.FSM_SBTX") == ["-du=work.FSM_SBTX"]
    assert regress.build_dut_scope_args(
        dut_module="FSM_SBTX", dut_instance="/tb_top/dut"
    ) == ["-instance=/tb_top/dut"]


def test_load_config_reads_dut_scope_and_overrides(tmp_path: Path) -> None:
    compile_f = tmp_path / "compile.f"
    compile_f.write_text("../tb/tb_top.sv\n", encoding="utf-8")
    cfg_path = tmp_path / "regress_list.json"
    cfg_path.write_text(
        json.dumps(
            {
                "top_module": "tb_top",
                "dut_module": "Priority_Encoder_SBTX",
                "compile_file": "compile.f",
                "tests": [
                    {"name": "sanity_test", "seeds": [101]},
                    {"name": "stress_test", "seeds": [201, 202]},
                ],
            }
        ),
        encoding="utf-8",
    )

    cfg = regress.load_config(cfg_path)
    assert cfg.dut_module == "Priority_Encoder_SBTX"
    assert cfg.dut_instance is None
    assert len(cfg.jobs) == 3

    cfg_ov = regress.load_config(
        cfg_path,
        test_filter="stress",
        seed_override=999,
        dut_instance_override="/tb_top/dut",
    )
    assert cfg_ov.dut_instance == "/tb_top/dut"
    assert [(j.test_name, j.seed) for j in cfg_ov.jobs] == [("stress_test", 999)]


def test_parse_uvm_log_pass_fail_and_signature_normalization(tmp_path: Path) -> None:
    pass_log = tmp_path / "pass.log"
    pass_log.write_text(
        "# --- UVM Report Summary ---\n# UVM_ERROR :    0\n# UVM_FATAL :    0\n",
        encoding="utf-8",
    )
    ok, reason, sig = regress.parse_uvm_log(pass_log)
    assert ok is True
    assert reason == "OK"
    assert sig == ""

    fail_log = tmp_path / "fail.log"
    fail_log.write_text(
        "# UVM_ERROR @ 1250ns: [SCB] Mismatch got=0xdeadbeef exp=0x12345678\n"
        "# UVM_ERROR :    1\n# UVM_FATAL :    0\n",
        encoding="utf-8",
    )
    ok, reason, sig = regress.parse_uvm_log(fail_log)
    assert ok is False
    assert "UVM_ERROR=1" in reason
    assert "@ <TIME>" in sig
    assert "<HEX>" in sig


def test_parse_cov_report_summary_and_write_json_summary(tmp_path: Path) -> None:
    sample_report = """
==============================================================================
>>> 1. DUT CODE COVERAGE SUMMARY (Priority_Encoder_SBTX)
==============================================================================
Coverage Summary By Design Unit:
    Enabled Coverage              Bins      Hits    Misses  Coverage
    ----------------              ----      ----    ------  --------
    Statements                      40        40         0   100.00%
    Branches                        20        19         1    95.00%
    Conditions                      10        10         0   100.00%
    Toggles                         50        45         5    90.00%

==============================================================================
>>> 2. FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY
==============================================================================
    Enabled Coverage              Bins      Hits    Misses    Weight  Coverage
    ----------------              ----      ----    ------    ------  --------
    Covergroups                      4        na        na         1    98.50%
Total coverage (filtered view): 98.50%

==============================================================================
>>> 3. SVA ASSERTIONS & COVER DIRECTIVES
==============================================================================
ASSERTION RESULTS:
--------------------------------------------------------------------
Name                 File(Line)                   Failure      Pass
                                                  Count        Count
--------------------------------------------------------------------
/tb_top/dut/u_sva/a_no_x
                     ../sva/pe_sbtx_sva.sv(34)
                                                        0        42
/tb_top/dut/u_sva/a_handshake
                     ../sva/pe_sbtx_sva.sv(45)
                                                        1        10
DIRECTIVE RESULTS:
"""
    parsed = regress.parse_cov_report_summary(sample_report)
    assert parsed["code_metrics"] == {
        "statements": 100.0,
        "branches": 95.0,
        "conditions": 100.0,
        "toggles": 90.0,
    }
    assert parsed["code_pct"] == 96.25
    assert parsed["functional_pct"] == 98.5
    assert parsed["covergroup_types"] == 4
    assert parsed["assertions_total"] == 2
    assert parsed["assertions_passed"] == 1
    assert parsed["assertions_failed"] == 1

    res = [
        regress.SimResult(
            job=regress.SimJob(test_name="sanity", seed=101),
            status="PASS",
            duration_sec=1.5,
            log_path=tmp_path / "sim.log",
            ucdb_path=tmp_path / "cov.ucdb",
            reason="OK",
        )
    ]
    summary_path = regress.write_json_summary(res, tmp_path, coverage=parsed)
    data = json.loads(summary_path.read_text(encoding="utf-8"))
    assert data["total"] == 1
    assert data["passed"] == 1
    assert data["coverage"]["code_pct"] == 96.25
    assert data["coverage"]["functional_pct"] == 98.5
    assert data["coverage"]["assertions_total"] == 2
