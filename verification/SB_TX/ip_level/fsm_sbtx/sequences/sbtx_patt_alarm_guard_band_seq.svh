`ifndef SBTX_PATT_ALARM_GUARD_BAND_SEQ_SVH
`define SBTX_PATT_ALARM_GUARD_BAND_SEQ_SVH

// T07: patt_alarm 32-cycle guard band hold & clean next-window resume across multiple ON/OFF windows
class sbtx_patt_alarm_guard_band_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_patt_alarm_guard_band_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_patt_alarm_guard_band_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Starting T07: sbtx_patt_alarm_guard_band_seq", UVM_LOW)

    send_reset(.n(4));
    drive_cycles(.n(3), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // Traverse 3 full ON->OFF->ON cycles with Patt_Recev=0
    repeat (6) begin
      wait_for_alarm_1ms(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));
    end

    // Observe fresh Patt_Gen_En=1 resume in the 4th ON window, then detect pattern & finish cleanly
    drive_cycles(.n(30), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1000));
    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_PATT_ALARM_GUARD_BAND_SEQ_SVH
