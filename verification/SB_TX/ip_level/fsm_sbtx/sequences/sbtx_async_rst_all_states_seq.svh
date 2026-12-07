`ifndef SBTX_ASYNC_RST_ALL_STATES_SEQ_SVH
`define SBTX_ASYNC_RST_ALL_STATES_SEQ_SVH

// T02: Asynchronous reset recovery in every FSM state + post-reset clean wipe check
class sbtx_async_rst_all_states_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_async_rst_all_states_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_async_rst_all_states_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned rand_off;
    `uvm_info(get_type_name(), "Starting T02: sbtx_async_rst_all_states_seq", UVM_LOW)

    // 1. Reset while in IDLE (with active Send_Pattern=1 & FIFO push during reset -> zero glitches)
    send_reset(.n(4), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .fifo_wr(1'b1), .data_marker_in(1'b1));
    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    send_reset(.n(3), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1), .fifo_wr(1'b0), .data_marker_in(1'b0));

    // 2. Reset mid-Pattern_Operational (mid-64UI active burst)
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    rand_off = $urandom_range(5, 50);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    send_reset(.n(4), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));

    // 3. Reset mid-Pattern_Operational (mid-32UI idle gap)
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_alarm_64(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));
    rand_off = $urandom_range(2, 20);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    send_reset(.n(4), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));

    // 4. Reset mid-Pattern_Off
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_alarm_1ms(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));
    rand_off = $urandom_range(10, 200);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    send_reset(.n(4), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));

    // 5. Reset mid-Pattern_Detected (after 1..2 post-detect iterations)
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycles(.n(15), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
    wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(300)); // enter Pattern_Detected
    wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(300)); // finish iter 0
    rand_off = $urandom_range(5, 60);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    send_reset(.n(4), .opcode(OPCODE_RESET), .send_pattern(1'b0), .patt_recev(1'b0));

    // 6. Reset mid-SERIALIZE during a 2-phase header (verifies Data_Marker_Out_reg wipe!)
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));
    push_fifo_word(.data_marker(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0)); // 2-phase header dm=1
    rand_off = $urandom_range(5, 50);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));
    send_reset(.n(4), .opcode(OPCODE_RESET), .send_pattern(1'b0), .patt_recev(1'b0));

    // 7. Post-reset clean verification:
    //    (a) Fresh SBINIT bring-up must require all 4 post-detect iterations
    //    (b) Next 1-phase FIFO msg must NOT have Ser_Done suppressed by stale Data_Marker_Out_reg
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    run_happy_bringup(.detect_delay_cycles(20), .out_reset_frames(1));
    push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_ASYNC_RST_ALL_STATES_SEQ_SVH
