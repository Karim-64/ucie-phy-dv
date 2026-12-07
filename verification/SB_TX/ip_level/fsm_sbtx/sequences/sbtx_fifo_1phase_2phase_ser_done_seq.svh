`ifndef SBTX_FIFO_1PHASE_2PHASE_SER_DONE_SEQ_SVH
`define SBTX_FIFO_1PHASE_2PHASE_SER_DONE_SEQ_SVH

// T11: FWFT 1-phase (96c) vs. back-to-back 2-phase (193c) & Ser_Done in SBINIT_done & post-SBINIT
class sbtx_fifo_1phase_2phase_ser_done_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_fifo_1phase_2phase_ser_done_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_fifo_1phase_2phase_ser_done_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [2:0] post_op;
    `uvm_info(get_type_name(), "Starting T11: sbtx_fifo_1phase_2phase_ser_done_seq", UVM_LOW)

    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // 1. Complete SBINIT bring-up + 1 Out_Reset_Mess frame
    run_happy_bringup(.detect_delay_cycles(20), .out_reset_frames(1));

    // 2. Drop Send_Pattern=0 while still in SBINIT -> back-to-back 1-phase & 2-phase {SBINIT done}
    push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    push_2phase_msg(.opcode(OPCODE_SBINIT), .bubble_cycles(0), .send_pattern(1'b0), .patt_recev(1'b0));
    push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // 3. Switch to post-SBINIT OPCODE -> randomized burst of back-to-back 1-phase & 2-phase msgs
    post_op = pick_post_sbinit_opcode();
    drive_cycles(.n(3), .rst_n(1'b1), .opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
    repeat (6) begin
      if ($urandom_range(0, 1))
        push_1phase_msg(.opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
      else
        push_2phase_msg(.opcode(post_op), .bubble_cycles(0), .send_pattern(1'b0), .patt_recev(1'b0));
    end
    wait_for_fifo_drain(.opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));

    drive_cycles(.n(5), .rst_n(1'b1), .opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_FIFO_1PHASE_2PHASE_SER_DONE_SEQ_SVH
