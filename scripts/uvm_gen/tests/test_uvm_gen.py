"""Unit & integration tests for scripts/uvm_gen (parsers, SVA bind, renderer, CLI)."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

UVM_GEN_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = UVM_GEN_DIR.parents[1]
EXAMPLES_DIR = UVM_GEN_DIR / "examples"
REGRESS_PY = REPO_ROOT / "scripts/uvm_regression_runner/regress.py"

if str(UVM_GEN_DIR) not in sys.path:
    sys.path.insert(0, str(UVM_GEN_DIR))

import generate_uvm  # noqa: E402
from uvm_gen.renderer import render_spec  # noqa: E402
from uvm_gen.xml_parser import SpecError, parse_spec  # noqa: E402


def _write_xml(tmp_path: Path, name: str, content: str) -> Path:
    path = tmp_path / name
    path.write_text(content.strip() + "\n", encoding="utf-8")
    return path


def _assert_spec_error(xml_path: Path, expected_substring: str) -> None:
    try:
        parse_spec(xml_path)
    except SpecError as exc:
        assert expected_substring.lower() in str(exc).lower(), (
            f"Expected {expected_substring!r} in SpecError, got: {exc}"
        )
        return
    raise AssertionError(f"Expected SpecError containing {expected_substring!r}, but parse succeeded")


def test_all_example_specs_render_with_sva_and_valid_regress_json(tmp_path: Path) -> None:
    example_names = [
        "mem_spec.xml",
        "demux_spec.xml",
        "byte_mapper_spec.xml",
        "pe_sbtx_spec.xml",
        "dual_clk_integration_spec.xml",
    ]
    for filename in example_names:
        spec_path = EXAMPLES_DIR / filename
        spec = parse_spec(spec_path)
        written = render_spec(spec, tmp_path)
        env_root = tmp_path / spec.name

        assert written, f"No files rendered for {filename}"
        sva_file = env_root / "sva" / f"{spec.name}_sva.sv"
        tb_top = env_root / "tb" / "tb_top.sv"
        compile_f = env_root / "sim" / "compile.f"
        run_do = env_root / "sim" / "run.do"
        regress_json = env_root / "sim" / "regress_list.json"

        assert sva_file.is_file(), f"Missing SVA file for {filename}"
        sva_text = sva_file.read_text(encoding="utf-8")
        assert f"module {spec.name}_sva" in sva_text
        assert "default clocking cb" in sva_text
        assert "default disable iff" in sva_text

        tb_text = tb_top.read_text(encoding="utf-8")
        if spec.dut is not None:
            assert f"bind {spec.dut.module_name} {spec.name}_sva" in tb_text
        else:
            assert f"{spec.name}_sva" in tb_text

        cf_text = compile_f.read_text(encoding="utf-8")
        assert f"../sva/{spec.name}_sva.sv" in cf_text
        assert cf_text.index(f"../sva/{spec.name}_sva.sv") < cf_text.index("../tb/tb_top.sv")

        run_do_text = run_do.read_text(encoding="utf-8")
        assert f"../sva/{spec.name}_sva.sv" in run_do_text
        assert "coverage report -assert -summary" in run_do_text

        # Generated regress_list.json must be valid JSON and accepted by regress.py --dry-run
        parsed_cfg = json.loads(regress_json.read_text(encoding="utf-8"))
        assert parsed_cfg["top_module"] == "tb_top"
        proc = subprocess.run(
            [sys.executable, str(REGRESS_PY), "--config", str(regress_json), "--dry-run"],
            capture_output=True,
            text=True,
            check=False,
        )
        assert proc.returncode == 0, f"regress.py --dry-run failed for {filename}: {proc.stderr}"


def test_single_agent_without_parameters_or_sva_has_no_empty_param_list(tmp_path: Path) -> None:
    xml_path = _write_xml(
        tmp_path,
        "plain_ip.xml",
        """
        <uvm_env name="plain_ip">
          <clock name="clk" period="10"/>
          <signals>
            <signal name="rst_n" width="1" direction="drv"/>
            <signal name="valid" width="1" direction="drv"/>
            <signal name="ready" width="1" direction="mon"/>
          </signals>
          <dut>
            <module_name>Plain_DUT</module_name>
            <port dut_port="clk"   signal="clk"/>
            <port dut_port="rst_n" signal="rst_n"/>
            <port dut_port="valid" signal="valid"/>
            <port dut_port="ready" signal="ready"/>
          </dut>
          <env>
            <has_scoreboard>true</has_scoreboard>
            <has_subscriber>false</has_subscriber>
            <has_sva>false</has_sva>
          </env>
        </uvm_env>
        """,
    )
    spec = parse_spec(xml_path)
    render_spec(spec, tmp_path)
    env_root = tmp_path / "plain_ip"

    assert not (env_root / "sva" / "plain_ip_sva.sv").exists()
    assert not (env_root / "components" / "plain_ip_subscriber.svh").exists()
    tb_text = (env_root / "tb" / "tb_top.sv").read_text(encoding="utf-8")
    assert "#()" not in tb_text
    assert "#5 clk = ~clk;" in tb_text
    assert "bind Plain_DUT" not in tb_text
    cf_text = (env_root / "sim" / "compile.f").read_text(encoding="utf-8")
    assert "plain_ip_sva.sv" not in cf_text


def test_multi_clock_direct_rtl_dir_and_cli_skip_local_rtl_folder(tmp_path: Path) -> None:
    rc = generate_uvm.main(
        [
            "--config",
            str(EXAMPLES_DIR / "dual_clk_integration_spec.xml"),
            "--out-dir",
            str(tmp_path),
            "--force",
        ]
    )
    assert rc == 0
    env_root = tmp_path / "cdc_bridge"

    # Direct repo <rtl_dir> skips creating an unused local RTL/ folder
    assert not (env_root / "RTL").exists()

    tb_text = (env_root / "tb" / "tb_top.sv").read_text(encoding="utf-8")
    assert "bit wr_clk;" in tb_text
    assert "bit rd_clk;" in tb_text
    assert "#5 wr_clk = ~wr_clk;" in tb_text
    assert "#2 rd_clk = ~rd_clk;" in tb_text
    assert ".wr_clk(wr_clk)" in tb_text
    assert ".rd_clk(rd_clk)" in tb_text
    assert "bind Async_Bridge_Top cdc_bridge_sva" in tb_text

    cf_text = (env_root / "sim" / "compile.f").read_text(encoding="utf-8")
    assert "+incdir+../../../../rtl/sb/tx" in cf_text
    assert "+incdir+../../../../rtl/pkg" in cf_text
    assert "../../../../rtl/pkg/Universal_pkg.sv" in cf_text
    assert "../../../../rtl/sb/tx/Async_Bridge_Top.sv" in cf_text

    dump_text = (env_root / "sim" / "dump.do").read_text(encoding="utf-8")
    assert "/tb_top/wr_clk" in dump_text
    assert "/tb_top/rd_clk" in dump_text

    sva_text = (env_root / "sva" / "cdc_bridge_sva.sv").read_text(encoding="utf-8")
    assert "default disable iff (!wr_rst_n);" in sva_text


def test_shared_interface_across_multiple_clock_domains(tmp_path: Path) -> None:
    xml_path = _write_xml(
        tmp_path,
        "shared_if_dual_clk.xml",
        """
        <uvm_env name="shared_cdc">
          <clocks>
            <clock name="clk_a" period="4"/>
            <clock name="clk_b" period="6"/>
          </clocks>
          <reset name="sys_rst" active_low="false"/>
          <interfaces>
            <interface name="bus">
              <signal name="valid" width="1" direction="drv"/>
              <signal name="data"  width="8" direction="mon"/>
            </interface>
          </interfaces>
          <agents count="2">
            <agent name="A" interface="bus" mode="active"  clock="clk_a"/>
            <agent name="B" interface="bus" mode="passive" clock="clk_b"/>
          </agents>
        </uvm_env>
        """,
    )
    spec = parse_spec(xml_path)
    render_spec(spec, tmp_path)
    env_root = tmp_path / "shared_cdc"

    if_text = (env_root / "interfaces" / "shared_cdc_bus_if.sv").read_text(encoding="utf-8")
    assert "input wire logic clk" in if_text

    tb_text = (env_root / "tb" / "tb_top.sv").read_text(encoding="utf-8")
    assert "a_if (.clk(clk_a));" in tb_text
    assert "b_if (.clk(clk_b));" in tb_text
    assert "shared_cdc_sva u_shared_cdc_sva" in tb_text

    sva_text = (env_root / "sva" / "shared_cdc_sva.sv").read_text(encoding="utf-8")
    assert "default disable iff (sys_rst);" in sva_text


def test_validation_errors_fail_fast(tmp_path: Path) -> None:
    both_clks = _write_xml(
        tmp_path,
        "both_clks.xml",
        """
        <uvm_env name="bad_env">
          <clock name="clk"/>
          <clocks><clock name="clk2"/></clocks>
          <interfaces><interface name="i"><signal name="a" width="1" direction="drv"/></interface></interfaces>
          <agents><agent name="A" interface="i"/></agents>
        </uvm_env>
        """,
    )
    _assert_spec_error(both_clks, "not both")

    unknown_agt_clk = _write_xml(
        tmp_path,
        "unknown_clk.xml",
        """
        <uvm_env name="bad_env">
          <clocks><clock name="lclk"/></clocks>
          <interfaces><interface name="i"><signal name="a" width="1" direction="drv"/></interface></interfaces>
          <agents><agent name="A" interface="i" clock="ghost_clk"/></agents>
        </uvm_env>
        """,
    )
    _assert_spec_error(unknown_agt_clk, "ghost_clk")

    bad_period = _write_xml(
        tmp_path,
        "bad_period.xml",
        """
        <uvm_env name="bad_env">
          <clock name="clk" period="-5"/>
          <signals>
            <signal name="a" width="1" direction="drv"/>
            <signal name="b" width="1" direction="mon"/>
          </signals>
        </uvm_env>
        """,
    )
    _assert_spec_error(bad_period, "@period")

    bad_sva_flag = _write_xml(
        tmp_path,
        "bad_sva.xml",
        """
        <uvm_env name="bad_env">
          <clock name="clk"/>
          <signals>
            <signal name="a" width="1" direction="drv"/>
            <signal name="b" width="1" direction="mon"/>
          </signals>
          <env><has_sva>maybe</has_sva></env>
        </uvm_env>
        """,
    )
    _assert_spec_error(bad_sva_flag, "has_sva")
