`ifndef SBTX_PATT_RECEV_IN_PATTERN_OFF_SEQ_SVH
`define SBTX_PATT_RECEV_IN_PATTERN_OFF_SEQ_SVH

// T04: Pattern detection during Pattern_Off quiet windows (intervals 1, 3, 5, 7)
class sbtx_patt_recev_in_pattern_off_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_patt_recev_in_pattern_off_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_patt_recev_in_pattern_off_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned target_off_intervals[4] = '{1, 3, 5, 7};
    int unsigned rand_delay;
    `uvm_info(get_type_name(), "Starting T04: sbtx_patt_recev_in_pattern_off_seq", UVM_LOW)

    foreach (target_off_intervals[i]) begin
      send_reset(.n(4));
      drive_cycles(.n(3), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

      // Wait through target_off_intervals[i] alarm_1ms pulses to enter that exact Pattern_Off window
      repeat (target_off_intervals[i]) begin
        wait_for_alarm_1ms(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));
      end

      // Wait a random offset inside Pattern_Off, then assert Patt_Recev=1
      rand_delay = $urandom_range(20, 400);
      drive_cycles(.n(rand_delay), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
      drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));

      // Direct transition Pattern_Off -> Pattern_Detected -> 4x iterations -> Patt_Cycle_Done
      wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1000));

      // Complete {SBINIT out of Reset} + {SBINIT done}
      wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));
      push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
      wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    end

    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_PATT_RECEV_IN_PATTERN_OFF_SEQ_SVH
