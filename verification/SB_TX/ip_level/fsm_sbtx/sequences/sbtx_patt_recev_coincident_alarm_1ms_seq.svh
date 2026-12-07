`ifndef SBTX_PATT_RECEV_COINCIDENT_ALARM_1MS_SEQ_SVH
`define SBTX_PATT_RECEV_COINCIDENT_ALARM_1MS_SEQ_SVH

// T10: Patt_Recev coincident with exact alarm_1ms at end of Pattern_Operational
//      AND at the 8th/final Pattern_Off timeout boundary (timer_cnt == 7, Trap #5)
class sbtx_patt_recev_coincident_alarm_1ms_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_patt_recev_coincident_alarm_1ms_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_patt_recev_coincident_alarm_1ms_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Starting T10: sbtx_patt_recev_coincident_alarm_1ms_seq", UVM_LOW)

    // Sub-case (a): Exact alarm_1ms at end of Pattern_Operational
    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_patt_alarm(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));
    drive_cycles(.n(PATT_ALARM_DELTA - 2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1)); // lands on exact alarm_1ms==1 in Pattern_Operational
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));

    // Sub-case (b): Exact 8th/final alarm_1ms at end of Pattern_Off (interval 7 timeout boundary)
    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    repeat (TIMER_CYCLES - 1) begin
      wait_for_alarm_1ms(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));
    end
    drive_cycles(.n(T1MS_CYCLES - 2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1)); // lands on exact 8th alarm_1ms==1 in Pattern_Off
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));

    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_PATT_RECEV_COINCIDENT_ALARM_1MS_SEQ_SVH
