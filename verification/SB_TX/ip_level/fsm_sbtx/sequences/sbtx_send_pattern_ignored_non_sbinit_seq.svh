`ifndef SBTX_SEND_PATTERN_IGNORED_NON_SBINIT_SEQ_SVH
`define SBTX_SEND_PATTERN_IGNORED_NON_SBINIT_SEQ_SVH

// T14: Send_Pattern ignored across all 6 post-SBINIT LTSM_state OPCODEs (MBINIT..TRAINERROR)
//      while FIFO messages drain cleanly with uncorrupted Ser_Done (Trap #3 CDC skew)
class sbtx_send_pattern_ignored_non_sbinit_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_send_pattern_ignored_non_sbinit_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_send_pattern_ignored_non_sbinit_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [2:0] post_sbinit_ops[6] = '{
      OPCODE_MBINIT, OPCODE_MBTRAIN, OPCODE_LINKINIT,
      OPCODE_ACTIVE, OPCODE_PHYRETRAIN, OPCODE_TRAINERROR
    };
    `uvm_info(get_type_name(), "Starting T14: sbtx_send_pattern_ignored_non_sbinit_seq", UVM_LOW)

    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    run_happy_bringup(.detect_delay_cycles(15), .out_reset_frames(1));

    // Sweep every post-SBINIT 3-bit LTSM_state OPCODE while holding Send_Pattern=1 + FIFO msgs
    foreach (post_sbinit_ops[i]) begin
      drive_cycles(.n(4), .rst_n(1'b1), .opcode(post_sbinit_ops[i]), .send_pattern(1'b1), .patt_recev(1'b0));
      push_1phase_msg(.opcode(post_sbinit_ops[i]), .send_pattern(1'b1), .patt_recev(1'b0));
      push_2phase_msg(.opcode(post_sbinit_ops[i]), .bubble_cycles(0), .send_pattern(1'b1), .patt_recev(1'b0));
      wait_for_fifo_drain(.opcode(post_sbinit_ops[i]), .send_pattern(1'b1), .patt_recev(1'b0));

      // Pulse Send_Pattern intermittently while draining another 1-phase message
      push_1phase_msg(.opcode(post_sbinit_ops[i]), .send_pattern(1'b0), .patt_recev(1'b0));
      drive_cycles(.n(15), .rst_n(1'b1), .opcode(post_sbinit_ops[i]), .send_pattern(1'b1), .patt_recev(1'b0));
      drive_cycles(.n(15), .rst_n(1'b1), .opcode(post_sbinit_ops[i]), .send_pattern(1'b0), .patt_recev(1'b0));
      wait_for_fifo_drain(.opcode(post_sbinit_ops[i]), .send_pattern(1'b1), .patt_recev(1'b0));
    end

    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_SEND_PATTERN_IGNORED_NON_SBINIT_SEQ_SVH
