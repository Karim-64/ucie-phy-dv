`ifndef SBTX_TIMEOUT_8MS_FIFO_LOCKOUT_SEQ_SVH
`define SBTX_TIMEOUT_8MS_FIFO_LOCKOUT_SEQ_SVH

// T05: Full 8 ms alternation timeout (8 x alarm_1ms) & post-timeout FIFO lockout check
class sbtx_timeout_8ms_fifo_lockout_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_timeout_8ms_fifo_lockout_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_timeout_8ms_fifo_lockout_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned n_msgs;
    `uvm_info(get_type_name(), "Starting T05: sbtx_timeout_8ms_fifo_lockout_seq", UVM_LOW)

    send_reset(.n(4));
    drive_cycles(.n(3), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // Run all 8 consecutive 1 ms ON/OFF intervals with Patt_Recev=0 -> 8th alarm_1ms exits to IDLE
    repeat (TIMER_CYCLES) begin
      wait_for_alarm_1ms(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));
    end

    // Drop Send_Pattern=0 immediately (Controller aborts after 8 ms timeout)
    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // Push randomized words into fifo_bfm -> verify IDLE strictly locks out FIFO (FIFO_RD=0)
    n_msgs = $urandom_range(2, 4);
    repeat (n_msgs) begin
      push_fifo_word(.data_marker($urandom_range(0, 1)), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    end
    drive_cycles(.n(20), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // Switch to TRAINERROR -> queued FIFO words drain cleanly
    wait_for_fifo_drain(.opcode(OPCODE_TRAINERROR), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_TRAINERROR), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_TIMEOUT_8MS_FIFO_LOCKOUT_SEQ_SVH
