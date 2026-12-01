`ifndef SBTX_SOFT_REENTRY_RESET_SBINIT_SEQ_SVH
`define SBTX_SOFT_REENTRY_RESET_SBINIT_SEQ_SVH

// T06: Soft re-entry TRAINERROR -> RESET -> SBINIT without hardware RST_n
// Exposes stale Patt_Recev_reg (Trap #1) and stale timer_cnt (Trap #2)
class sbtx_soft_reentry_reset_sbinit_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_soft_reentry_reset_sbinit_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_soft_reentry_reset_sbinit_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [2:0] post_op;
    `uvm_info(get_type_name(), "Starting T06: sbtx_soft_reentry_reset_sbinit_seq", UVM_LOW)

    send_reset(.n(4));
    drive_cycles(.n(3), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // 1. Complete first bring-up after 2 intervals (so RTL timer_cnt would be non-zero if stale)
    repeat (2) begin
      wait_for_alarm_1ms(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));
    end
    drive_cycles(.n(20), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1000));
    wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));

    // 2. Leave SBINIT to a random post-SBINIT OPCODE (e.g. TRAINERROR / ACTIVE) and drain a FIFO msg
    post_op = pick_post_sbinit_opcode();
    drive_cycles(.n(3), .rst_n(1'b1), .opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
    push_1phase_msg(.opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_fifo_drain(.opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));

    // 3. Soft transition -> OPCODE_RESET (without hardware RST_n): verify quiescent even with FIFO & Send_Pattern
    drive_cycles(.n(3), .rst_n(1'b1), .opcode(OPCODE_RESET), .send_pattern(1'b0), .patt_recev(1'b0));
    push_1phase_msg(.opcode(OPCODE_RESET), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycles(.n(6), .rst_n(1'b1), .opcode(OPCODE_RESET), .send_pattern(1'b1), .patt_recev(1'b0));

    // 4. Re-enter OPCODE_SBINIT WITHOUT asserting RST_n
    //    Phase A: with Send_Pattern=0 and queued FIFO word -> must remain locked out (FIFO_RD=0)
    drive_cycles(.n(12), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    //    Phase B: assert Send_Pattern=1 with Patt_Recev=0 -> must enter Pattern_Operational
    //             (NOT Pattern_Detected shortcut), then complete fresh bring-up
    drive_cycles(.n(40), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1000));

    // Drain the queued FIFO word once bring-up finishes and Send_Pattern drops
    wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));
    wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_SOFT_REENTRY_RESET_SBINIT_SEQ_SVH
