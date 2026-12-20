`ifndef TOGGLE_SYNCHRONIZER_SCOREBOARD_SVH
`define TOGGLE_SYNCHRONIZER_SCOREBOARD_SVH

`include "toggle_synchronizer_decls.svh"

class toggle_synchronizer_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(toggle_synchronizer_scoreboard)

  uvm_analysis_imp_fast #(toggle_synchronizer_fast_sequence_item, toggle_synchronizer_scoreboard) fast_imp;
  uvm_analysis_imp_slow #(toggle_synchronizer_slow_sequence_item, toggle_synchronizer_scoreboard) slow_imp;

  // ---------- reference model state (mirrors the RTL flops) ----------
  bit  m_toggle_ff = 0;      // fast domain
  bit  m_toggle_prev = 0;    // value of m_toggle_ff before its last change
  time m_toggle_time = 0;    // time of the last change
  bit  m_sync_ff1 = 0;       // slow domain
  bit  m_sync_ff2 = 0;
  bit  m_toggle_sync = 0;

  bit  s_rst_seen = 0;       // skip checks until the DUT has seen a reset (outputs are X before)

  int unsigned in_cnt, exp_pulse_cnt, out_cnt, chk_cnt, err_cnt;


  function new(string name = "toggle_synchronizer_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    fast_imp = new("fast_imp", this);
    slow_imp = new("slow_imp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write_fast(toggle_synchronizer_fast_sequence_item t);
    bit f_rst   = (t.f_rst_n != 1'b1);
    bit new_tog = m_toggle_ff;

    if (f_rst)                      new_tog = 0;
    else if (t.event_in == 1'b1) begin
      new_tog = ~m_toggle_ff;
      in_cnt++;
    end

    if (new_tog != m_toggle_ff) begin
      m_toggle_prev = m_toggle_ff;
      m_toggle_ff   = new_tog;
      m_toggle_time = $time;
    end
  endfunction

  function void write_slow(toggle_synchronizer_slow_sequence_item t);
    bit s_rst = (t.s_rst_n != 1'b1);
    bit tog_at_edge;
    bit exp_out;

    if (s_rst) s_rst_seen = 1;

    // value of toggle_ff that the slow flop captures at THIS edge.
    // if the fast model already updated at this same time, use the old value
    // (the DUT samples the value from before the edge)
    tog_at_edge = (m_toggle_time == $time) ? m_toggle_prev : m_toggle_ff;

    // 1) check: the monitor samples the pre-edge state, so compare against the model's current state
    exp_out = s_rst ? 1'b0 : (m_sync_ff2 ^ m_toggle_sync);
    if (exp_out) exp_pulse_cnt++;

    if (s_rst_seen) begin
      chk_cnt++;
      if (t.event_out == 1'b1) out_cnt++;
      if (t.event_out != exp_out) begin
        err_cnt++;
        `uvm_error("TOGGLE_SYNC_SB",
          $sformatf("event_out mismatch: exp=%0b act=%0b | model: toggle_ff=%0b sync_ff1=%0b sync_ff2=%0b toggle_sync=%0b",
                    exp_out, t.event_out, tog_at_edge, m_sync_ff1, m_sync_ff2, m_toggle_sync))
      end
    end

    // 2) update the model flops (same as the RTL clock edge)
    if (s_rst) begin
      m_sync_ff1    = 0;
      m_sync_ff2    = 0;
      m_toggle_sync = 0;
    end else begin
      m_toggle_sync = m_sync_ff2;
      m_sync_ff2    = m_sync_ff1;
      m_sync_ff1    = tog_at_edge;
    end
  endfunction

  function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    `uvm_info("TOGGLE_SYNC_SB",
      $sformatf("event_in=%0d event_out pulses=%0d (expected %0d) | checks=%0d errors=%0d",
                in_cnt, out_cnt, exp_pulse_cnt, chk_cnt, err_cnt), UVM_LOW)
    if (in_cnt != exp_pulse_cnt)
      `uvm_info("TOGGLE_SYNC_SB",
        $sformatf("%0d event_in(s) merged/dropped by the synchronizer (expected behavior when events are close together)",
                  (in_cnt > exp_pulse_cnt) ? in_cnt - exp_pulse_cnt : 0), UVM_LOW)
  endfunction

  function void report_phase(uvm_phase phase);
    // TODO: Report scoreboard statistics (e.g. total passed/failed)
  endfunction
endclass

`endif // TOGGLE_SYNCHRONIZER_SCOREBOARD_SVH
