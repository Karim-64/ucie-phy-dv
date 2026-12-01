`ifndef SBTX_SEND_PATTERN_DROP_MID_SERIALIZE_SEQ_SVH
`define SBTX_SEND_PATTERN_DROP_MID_SERIALIZE_SEQ_SVH

// T15: Send_Pattern dropped (1 -> 0) mid-SERIALIZE during Out_Reset_Mess & FIFO frames (Trap #3)
class sbtx_send_pattern_drop_mid_serialize_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_send_pattern_drop_mid_serialize_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_send_pattern_drop_mid_serialize_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned rand_off;
    `uvm_info(get_type_name(), "Starting T15: sbtx_send_pattern_drop_mid_serialize_seq", UVM_LOW)

    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    run_happy_bringup(.detect_delay_cycles(15), .out_reset_frames(0));

    // (a1) Drop Send_Pattern mid-64UI active window of an Out_Reset_Mess frame -> Ser_Done MUST stay 0!
    push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0)); // Out_Reset_Mess preempts FIFO, enters SERIALIZE
    rand_off = $urandom_range(5, 45);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0), .max_cycles(200));
    // Queued FIFO word drains next with Ser_Done = 1
    wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // (a2) Drop Send_Pattern mid-32UI idle window of an Out_Reset_Mess frame -> Ser_Done MUST stay 0!
    wait_for_alarm_64(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));
    rand_off = $urandom_range(3, 20);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0), .max_cycles(100));

    // (b) Drop Send_Pattern mid-SERIALIZE of a normal post-SBINIT FIFO frame -> Ser_Done MUST be 1!
    drive_cycles(.n(3), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b1), .patt_recev(1'b0));
    push_1phase_msg(.opcode(OPCODE_ACTIVE), .send_pattern(1'b1), .patt_recev(1'b0));
    rand_off = $urandom_range(5, 50);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b1), .patt_recev(1'b0));
    wait_for_fifo_drain(.opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));

    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_SEND_PATTERN_DROP_MID_SERIALIZE_SEQ_SVH
