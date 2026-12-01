`ifndef SBTX_PATT_SHORTCUT_RESET_SKEW_SEQ_SVH
`define SBTX_PATT_SHORTCUT_RESET_SKEW_SEQ_SVH

// T03: Reset-exit skew shortcut (IDLE -> Pattern_Detected directly, bypassing Pattern_Operational)
class sbtx_patt_shortcut_reset_skew_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_patt_shortcut_reset_skew_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_patt_shortcut_reset_skew_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned idle_delay;
    logic [2:0]  post_op;
    `uvm_info(get_type_name(), "Starting T03: sbtx_patt_shortcut_reset_skew_seq", UVM_LOW)

    repeat (2) begin
      send_reset(.n(4));
      drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_RESET), .send_pattern(1'b0), .patt_recev(1'b0));

      // Park in SBINIT IDLE with Send_Pattern=0 while Patt_Recev=1 arrives (late-booting Die B)
      idle_delay = $urandom_range(3, 15);
      drive_cycles(.n(idle_delay), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b1));

      // Assert Send_Pattern=1 -> direct shortcut IDLE -> Pattern_Detected (Start_1ms stays 0)
      wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1), .max_cycles(800));

      // Loop {SBINIT out of Reset}
      repeat ($urandom_range(1, 2)) begin
        wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));
      end

      // Drain {SBINIT done} while still in SBINIT
      push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
      wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

      // Proceed cleanly to post-SBINIT OPCODE traffic
      post_op = pick_post_sbinit_opcode();
      drive_cycles(.n(3), .rst_n(1'b1), .opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
      push_1phase_msg(.opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
      wait_for_fifo_drain(.opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
    end

    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_PATT_SHORTCUT_RESET_SKEW_SEQ_SVH
