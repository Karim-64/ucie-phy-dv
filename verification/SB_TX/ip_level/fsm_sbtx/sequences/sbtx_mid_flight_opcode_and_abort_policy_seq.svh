`ifndef SBTX_MID_FLIGHT_OPCODE_AND_ABORT_POLICY_SEQ_SVH
`define SBTX_MID_FLIGHT_OPCODE_AND_ABORT_POLICY_SEQ_SVH

// T16: Abrupt mid-flight controller transitions:
//   (a) OPCODE switch mid-SERIALIZE (SBINIT -> post-SBINIT, post-SBINIT -> RESET/SBINIT)
//   (b) Send_Pattern drop mid-Pattern_Operational & mid-Pattern_Off (Policy A: IDLE-only evaluation)
class sbtx_mid_flight_opcode_and_abort_policy_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_mid_flight_opcode_and_abort_policy_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_mid_flight_opcode_and_abort_policy_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned rand_off;
    logic [2:0]  post_op;
    `uvm_info(get_type_name(), "Starting T16: sbtx_mid_flight_opcode_and_abort_policy_seq", UVM_LOW)

    // (a) OPCODE change mid-SERIALIZE: SBINIT -> post-SBINIT, then post-SBINIT -> RESET
    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    run_happy_bringup(.detect_delay_cycles(15), .out_reset_frames(1));

    // Start FIFO message in SBINIT (SBINIT_done), switch OPCODE to post-SBINIT mid-SERIALIZE
    post_op = pick_post_sbinit_opcode();
    push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    rand_off = $urandom_range(10, 50);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_fifo_drain(.opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));

    // Start FIFO message in post-SBINIT, switch OPCODE to OPCODE_RESET mid-SERIALIZE (frame must finish cleanly)
    push_1phase_msg(.opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
    rand_off = $urandom_range(10, 50);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_fifo_drain(.opcode(OPCODE_RESET), .send_pattern(1'b0), .patt_recev(1'b0));

    // (b1) Drop Send_Pattern=0 mid-Pattern_Operational (Policy A: finishes cleanly without truncation)
    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    rand_off = $urandom_range(10, 50);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycles(.n(20), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b1));
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0), .max_cycles(1000));

    // (b2) Drop Send_Pattern=0 mid-Pattern_Off (Policy A: continues alternation cleanly)
    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_alarm_1ms(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500)); // enter Pattern_Off
    rand_off = $urandom_range(20, 150);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycles(.n(20), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b1));
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0), .max_cycles(1000));

    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_MID_FLIGHT_OPCODE_AND_ABORT_POLICY_SEQ_SVH
