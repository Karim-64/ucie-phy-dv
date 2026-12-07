`ifndef SBTX_PATT_RECEV_MID_ACTIVE_AND_ALARM32_SEQ_SVH
`define SBTX_PATT_RECEV_MID_ACTIVE_AND_ALARM32_SEQ_SVH

// T08: Patt_Recev arrival in Pattern_Operational during:
//   (a) mid-64UI active burst, (b) mid-32UI idle phase, (c) exact alarm_32 cycle (Trap #4)
class sbtx_patt_recev_mid_active_and_alarm32_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_patt_recev_mid_active_and_alarm32_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_patt_recev_mid_active_and_alarm32_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned rand_off;
    `uvm_info(get_type_name(), "Starting T08: sbtx_patt_recev_mid_active_and_alarm32_seq", UVM_LOW)

    // Sub-case (a): Patt_Recev mid-64UI active burst
    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_start_1ms(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(50));
    rand_off = $urandom_range(5, 50);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1000));

    // Sub-case (b): Patt_Recev mid-32UI idle phase (between alarm_64 and alarm_32)
    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_alarm_64(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));
    rand_off = $urandom_range(3, 24);
    drive_cycles(.n(rand_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1000));

    // Sub-case (c): Patt_Recev on the EXACT alarm_32 cycle (30 drive cycles after seeing alarm_64==1)
    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_alarm_64(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));
    drive_cycles(.n(29), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1)); // lands on exact alarm_32==1 cycle
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1000));

    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_PATT_RECEV_MID_ACTIVE_AND_ALARM32_SEQ_SVH
