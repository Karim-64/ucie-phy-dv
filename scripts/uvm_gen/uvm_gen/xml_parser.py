"""
XML -> UvmEnvSpec parsing and validation.

Validation philosophy: fail loudly and specifically before any file is
written. A generator that silently drops a bad reference and produces
plausible-looking-but-wrong SystemVerilog is worse than one that refuses
to run.
"""
from __future__ import annotations

import re
from pathlib import Path
from typing import TYPE_CHECKING
from xml.etree import ElementTree as ET

from .model import (ClockSpec, DutPortSpec, DutSpec, EnvFlags, ParamSpec, ResetSpec,
                    SignalSpec, UvmEnvSpec)

if TYPE_CHECKING:
    from .multi_model import MultiEnvSpec

_IDENTIFIER_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")

# Used to check that a localparam value only refers to constants declared before it.
_SIZED_LITERAL_RE = re.compile(r"\d*'[sS]?[bBoOdDhH][0-9a-fA-F_xXzZ?]+")
_SYSTEM_NAME_RE = re.compile(r"\$\w+")
_IDENT_FIND_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")

_RESERVED_SIGNAL_NAMES = {"clk"}  # the clock is declared separately; don't let it collide


class SpecError(ValueError):
    """Raised for any structurally or semantically invalid config. Always carries
    enough context (what/where) for the user to fix the XML without guessing."""


def _require_identifier(value: str, what: str) -> str:
    if not value or not _IDENTIFIER_RE.match(value):
        raise SpecError(
            f"{what} must be a valid SystemVerilog identifier, got: {value!r}"
        )
    return value


_EXPR_CHARS_RE = re.compile(r"[A-Za-z0-9_\s+\-*/%()<>]*")
_NUMERIC_EXPR_RE = re.compile(r"[0-9+\-*/%()\s]+")


def _check_size(value: str, what: str, known: set[str]) -> str:
    """A width/depth/unpacked size: a positive integer literal, a declared
    parameter/localparam name, or a constant expression over them (e.g. '2*NC',
    'NC+8', '$clog2(DEPTH)'). A purely numeric expression ('2*32') is folded to its value."""
    value = value.strip()
    if not value:
        raise SpecError(f"{what} is empty")

    if value.isdigit():
        if int(value) < 1:
            raise SpecError(f"{what} is a non-positive literal: {value}")
        return value

    stripped = _SYSTEM_NAME_RE.sub("", _SIZED_LITERAL_RE.sub("", value))
    if not _EXPR_CHARS_RE.fullmatch(stripped):
        raise SpecError(
            f"{what} '{value}' contains characters that are not allowed in a size "
            f"expression (allowed: names, integers, + - * / % ( ) << >>)"
        )
    for ident in _IDENT_FIND_RE.findall(stripped):
        if ident not in known:
            raise SpecError(
                f"{what} '{value}' refers to '{ident}', which is not a declared "
                f"<parameter>/<localparam>"
            )

    # Fold pure-number expressions ('2*32' -> '64') so the output reads [63:0].
    if _NUMERIC_EXPR_RE.fullmatch(value) and "**" not in value and "//" not in value:
        try:
            folded = int(eval(value.replace("/", "//"), {"__builtins__": {}}, {}))  # noqa: S307 (charset-restricted)
        except Exception as e:  # malformed such as '2*', '(3'
            raise SpecError(f"{what} '{value}' is not a valid expression: {e}") from e
        if folded < 1:
            raise SpecError(f"{what} '{value}' evaluates to a non-positive value ({folded})")
        return str(folded)
    return value


def _text(node: ET.Element | None, tag: str, parent_desc: str) -> str:
    if node is None:
        raise SpecError(f"Missing required element <{tag}> under {parent_desc}")
    value = (node.text or "").strip()
    if not value:
        raise SpecError(f"<{tag}> under {parent_desc} is empty")
    return value


def parse_spec(xml_path: str | Path) -> UvmEnvSpec | MultiEnvSpec:
    """Parse an XML spec. Returns a UvmEnvSpec (legacy single-agent format, root
    <signals>) or a MultiEnvSpec (multi-agent format, root <agents>)."""
    xml_path = Path(xml_path)
    if not xml_path.exists():
        raise SpecError(f"Config file not found: {xml_path}")

    try:
        tree = ET.parse(xml_path)
    except ET.ParseError as e:
        raise SpecError(f"Malformed XML in {xml_path}: {e}") from e

    root = tree.getroot()
    if root.tag != "uvm_env":
        raise SpecError(f"Root element must be <uvm_env>, got <{root.tag}>")

    if root.find("agents") is not None:
        if root.find("signals") is not None:
            raise SpecError(
                "<agents> and a top-level <signals> cannot be combined: in the multi-agent "
                "format signals are declared inside <interfaces><interface>"
            )
        from .multi_parser import parse_multi  # local import: multi_parser imports this module
        return parse_multi(root)

    return _parse_single(root)


def parse_parameters(root: ET.Element) -> tuple[list[ParamSpec], list[ParamSpec], set[str]]:
    """Parse the optional <parameters> block. Returns (parameters, localparams, all names)."""
    parameters: list[ParamSpec] = []
    seen_params: set[str] = set()
    localparams: list[ParamSpec] = []
    params_node = root.find("parameters")
    if params_node is not None:
        for p in params_node.findall("parameter"):
            pname = _require_identifier(p.get("name", ""), "parameter/@name")
            pvalue = p.get("value")
            if pvalue is None or not pvalue.strip():
                raise SpecError(f"parameter '{pname}' is missing a non-empty @value")
            if pname in seen_params:
                raise SpecError(f"Duplicate parameter name: '{pname}'")
            seen_params.add(pname)
            parameters.append(ParamSpec(name=pname, value=pvalue.strip()))

        # All <parameter>s are emitted before any <localparam>, so a localparam may use any
        # parameter plus any localparam declared EARLIER in the XML.
        for lp in params_node.findall("localparam"):
            lname = _require_identifier(lp.get("name", ""), "localparam/@name")
            lvalue = lp.get("value")
            if lvalue is None or not lvalue.strip():
                raise SpecError(f"localparam '{lname}' is missing a non-empty @value")
            lvalue = lvalue.strip()
            if lname in seen_params:
                raise SpecError(f"Duplicate parameter/localparam name: '{lname}'")
            stripped = _SYSTEM_NAME_RE.sub("", _SIZED_LITERAL_RE.sub("", lvalue))
            for ident in _IDENT_FIND_RE.findall(stripped):
                if ident not in seen_params:
                    raise SpecError(
                        f"localparam '{lname}' value '{lvalue}' refers to '{ident}', which is "
                        f"not a <parameter> or an earlier <localparam>"
                    )
            seen_params.add(lname)
            localparams.append(ParamSpec(name=lname, value=lvalue))

    return parameters, localparams, seen_params


def parse_signal(s: ET.Element, known_consts: set[str], reserved: set[str],
                 clock_name: str, where: str = "") -> SignalSpec:
    """Parse one <signal> element (name/width/direction/depth/unpacked/idle)."""
    sname = _require_identifier(s.get("name", ""), f"{where}signal/@name")
    if sname in reserved or sname == clock_name:
        raise SpecError(f"{where}signal '{sname}' collides with the clock name '{clock_name}'")

    width = s.get("width", "").strip()
    if not width:
        raise SpecError(f"{where}signal '{sname}' is missing @width")
    width = _check_size(width, f"{where}signal '{sname}' width", known_consts)

    # optional packed outer dimension:  logic [depth-1:0][width-1:0] name
    depth_raw = s.get("depth")
    depth = (_check_size(depth_raw, f"{where}signal '{sname}' depth", known_consts)
             if depth_raw is not None else None)

    # optional unpacked dimension:      logic [width-1:0] name [unpacked-1:0]
    unp_raw = s.get("unpacked")
    unpacked = (_check_size(unp_raw, f"{where}signal '{sname}' unpacked", known_consts)
                if unp_raw is not None else None)

    direction = s.get("direction", "").strip()
    if direction not in ("drv", "mon"):
        raise SpecError(
            f"{where}signal '{sname}' has direction '{direction}'; must be 'drv' or 'mon'"
        )

    # optional idle/default value used by generated sequence helpers (e.g. rst_n idle="1")
    idle = s.get("idle")
    if idle is not None:
        idle = idle.strip()
        if not idle or not re.fullmatch(r"[A-Za-z0-9_'\s+\-*/()]+", idle):
            raise SpecError(f"{where}signal '{sname}' has an invalid @idle value: {idle!r}")

    return SignalSpec(name=sname, width=width, direction=direction, depth=depth,
                      unpacked=unpacked, idle=idle)


def parse_bool(node: ET.Element | None, tag: str, default: bool) -> bool:
    if node is None:
        return default
    val = (node.text or "").strip().lower()
    if val not in ("true", "false"):
        raise SpecError(f"<{tag}> must be 'true' or 'false', got: {node.text!r}")
    return val == "true"


def parse_clock_node(clock_node: ET.Element, where: str = "clock") -> ClockSpec:
    """Parse one `<clock name="..." [period="..."]/>` element."""
    name = _require_identifier(clock_node.get("name", ""), f"{where}/@name")
    period_raw = clock_node.get("period")
    if period_raw is None:
        return ClockSpec(name=name, period="2")
    period_str = period_raw.strip()
    try:
        period_val = float(period_str)
    except ValueError as e:
        raise SpecError(
            f"{where} '{name}' has invalid @period {period_raw!r}; must be a positive number"
        ) from e
    if period_val <= 0:
        raise SpecError(
            f"{where} '{name}' @period must be > 0, got: {period_raw!r}"
        )
    return ClockSpec(name=name, period=period_str)


def parse_reset_node(root: ET.Element) -> ResetSpec | None:
    """Parse optional `<reset name="..." active_low="true|false"/>`."""
    reset_node = root.find("reset")
    if reset_node is None:
        return None
    name = _require_identifier(reset_node.get("name", ""), "reset/@name")
    raw_pol = reset_node.get("active_low")
    if raw_pol is None:
        active_low = True
    else:
        val = raw_pol.strip().lower()
        if val not in ("true", "false"):
            raise SpecError(f"reset/@active_low must be 'true' or 'false', got: {raw_pol!r}")
        active_low = val == "true"
    return ResetSpec(name=name, active_low=active_low)


def parse_dut_paths(dut_node: ET.Element) -> tuple[str, list[str], list[str]]:
    """Parse optional `<rtl_dir>`, `<incdir>`, and `<rtl_file>` children of `<dut>`."""
    rtl_dir_node = dut_node.find("rtl_dir")
    rtl_dir = (
        _text(rtl_dir_node, "rtl_dir", "<dut>").replace("\\", "/")
        if rtl_dir_node is not None
        else "../RTL"
    )
    incdirs = [
        _text(node, "incdir", "<dut>").replace("\\", "/")
        for node in dut_node.findall("incdir")
    ]
    rtl_files = [
        _text(node, "rtl_file", "<dut>").replace("\\", "/")
        for node in dut_node.findall("rtl_file")
    ]
    return rtl_dir, incdirs, rtl_files


def _parse_single(root: ET.Element) -> UvmEnvSpec:
    agent_name = _require_identifier(root.get("name", ""), "uvm_env/@name")
    parameters, localparams, seen_params = parse_parameters(root)

    # ---- clock & optional reset ----
    clock_node = root.find("clock")
    if clock_node is None:
        raise SpecError("Missing required <clock name=\"...\"/> element")
    clock_spec = parse_clock_node(clock_node)
    clock_name = clock_spec.name
    reset_spec = parse_reset_node(root)

    # ---- signals ----
    signals: list[SignalSpec] = []
    seen_signals: set[str] = set()
    signals_node = root.find("signals")
    if signals_node is None or not list(signals_node.findall("signal")):
        raise SpecError("<signals> must contain at least one <signal>")

    for s in signals_node.findall("signal"):
        sig = parse_signal(s, seen_params, _RESERVED_SIGNAL_NAMES, clock_name)
        if sig.name in seen_signals:
            raise SpecError(f"Duplicate signal name: '{sig.name}'")
        seen_signals.add(sig.name)
        signals.append(sig)

    if not any(s.is_driven for s in signals):
        raise SpecError("At least one signal must have direction=\"drv\" (nothing to drive)")
    if not any(s.is_monitored for s in signals):
        raise SpecError("At least one signal must have direction=\"mon\" (nothing to sample)")

    signal_names = {s.name for s in signals}

    # ---- dut ----
    dut: DutSpec | None = None
    dut_node = root.find("dut")
    if dut_node is not None:
        module_name = _require_identifier(
            _text(dut_node.find("module_name"), "module_name", "<dut>"), "dut/module_name"
        )
        inst_node = dut_node.find("instance_name")
        instance_name = (
            _require_identifier(_text(inst_node, "instance_name", "<dut>"), "dut/instance_name")
            if inst_node is not None
            else "dut"
        )

        ports: list[DutPortSpec] = []
        seen_dut_ports: set[str] = set()
        port_nodes = dut_node.findall("port")
        if not port_nodes:
            raise SpecError("<dut> is present but declares no <port> elements")

        for p in port_nodes:
            dut_port = _require_identifier(p.get("dut_port", ""), "dut/port/@dut_port")
            sig_ref = _require_identifier(p.get("signal", ""), "dut/port/@signal")
            if dut_port in seen_dut_ports:
                raise SpecError(f"Duplicate DUT port mapping for '{dut_port}'")
            seen_dut_ports.add(dut_port)
            if sig_ref != clock_name and sig_ref not in signal_names:
                raise SpecError(
                    f"<dut> port '{dut_port}' references signal '{sig_ref}', which is "
                    f"neither the clock ('{clock_name}') nor a declared <signal>"
                )
            ports.append(DutPortSpec(dut_port=dut_port, signal=sig_ref))

        # Every driven/monitored signal should usually be wired to the DUT, but we only
        # warn-by-omission is not available here (no logging channel agreed), so we just
        # don't require full coverage -- partial port lists are valid (e.g. DUT has extra
        # unused ports). We DO require the reverse (above): every mapped signal must exist.

        rtl_dir, incdirs, rtl_files = parse_dut_paths(dut_node)
        dut = DutSpec(
            module_name=module_name,
            instance_name=instance_name,
            ports=ports,
            rtl_files=rtl_files,
            rtl_dir=rtl_dir,
            incdirs=incdirs,
        )

    # ---- env flags ----
    env_flags = EnvFlags()
    env_node = root.find("env")
    if env_node is not None:
        env_flags.has_scoreboard = parse_bool(
            env_node.find("has_scoreboard"), "has_scoreboard", True
        )
        env_flags.has_subscriber = parse_bool(
            env_node.find("has_subscriber"), "has_subscriber", True
        )
        env_flags.has_sva = parse_bool(
            env_node.find("has_sva"), "has_sva", True
        )

    return UvmEnvSpec(
        name=agent_name,
        clock_name=clock_name,
        parameters=parameters,
        localparams=localparams,
        signals=signals,
        dut=dut,
        env=env_flags,
        clock_period=clock_spec.period,
        reset=reset_spec,
    )
