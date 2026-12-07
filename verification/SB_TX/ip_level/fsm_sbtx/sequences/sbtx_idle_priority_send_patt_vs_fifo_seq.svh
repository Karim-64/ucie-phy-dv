`ifndef SBTX_IDLE_PRIORITY_SEND_PATT_VS_FIFO_SEQ_SVH
`define SBTX_IDLE_PRIORITY_SEND_PATT_VS_FIFO_SEQ_SVH

// T13: IDLE arbitration — RESET quiescent check + Send_Pattern preempts non-empty FIFO in SBINIT
class sbtx_idle_priority_send_patt_vs_fifo_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_idle_priority_send_patt_vs_fifo_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_idle_priority_send_patt_vs_fifo_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Starting T13: sbtx_idle_priority_send_patt_vs_fifo_seq", UVM_LOW)

    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_RESET), .send_pattern(1'b0), .patt_recev(1'b0));

    // Pre-load FIFO while in OPCODE_RESET: verify RESET ignores BOTH Empty_Flag=0 AND Send_Pattern=1
    push_1phase_msg(.opcode(OPCODE_RESET), .send_pattern(1'b0), .patt_recev(1'b0));
    push_2phase_msg(.opcode(OPCODE_RESET), .bubble_cycles(0), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_RESET), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_RESET), .send_pattern(1'b1), .patt_recev(1'b0));

    // Enter SBINIT standby (PattDone=0, Send_Pattern=0, Empty_Flag=0 -> FIFO_RD=0)
    drive_cycles(.n(8), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // (a) PattDone=0 + Send_Pattern=1 + Empty_Flag=0 -> Pattern_Operational wins, FIFO untouched
    drive_cycles(.n(25), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1000));

    // (b) PattDone=1 + Send_Pattern=1 + Empty_Flag=0 -> Out_Reset_Mess wins over FIFO across 2 loops
    repeat (2) begin
      wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));
    end

    // (c) Drop Send_Pattern=0 -> all pre-loaded FIFO words drain in exact order with valid Ser_Done
    wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_IDLE_PRIORITY_SEND_PATT_VS_FIFO_SEQ_SVH
