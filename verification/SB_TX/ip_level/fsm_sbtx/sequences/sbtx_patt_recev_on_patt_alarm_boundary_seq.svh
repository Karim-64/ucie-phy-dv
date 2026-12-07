`ifndef SBTX_PATT_RECEV_ON_PATT_ALARM_BOUNDARY_SEQ_SVH
`define SBTX_PATT_RECEV_ON_PATT_ALARM_BOUNDARY_SEQ_SVH

// T09: Patt_Recev coincident with exact patt_alarm pulse & inside 32-cycle guard band
class sbtx_patt_recev_on_patt_alarm_boundary_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_patt_recev_on_patt_alarm_boundary_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_patt_recev_on_patt_alarm_boundary_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned guard_off;
    `uvm_info(get_type_name(), "Starting T09: sbtx_patt_recev_on_patt_alarm_boundary_seq", UVM_LOW)

    // Sub-case (a): Patt_Recev asserted on the EXACT cycle patt_alarm==1 fires
    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_start_1ms(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(50));
    drive_cycles(.n(T1MS_CYCLES - 32 - 2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1)); // lands on exact patt_alarm==1 cycle
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(2000));

    // Sub-case (b): Patt_Recev asserted inside the 32-cycle guard band (between patt_alarm and alarm_1ms)
    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_patt_alarm(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));
    guard_off = $urandom_range(2, 22);
    drive_cycles(.n(guard_off), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(2000));

    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_PATT_RECEV_ON_PATT_ALARM_BOUNDARY_SEQ_SVH
