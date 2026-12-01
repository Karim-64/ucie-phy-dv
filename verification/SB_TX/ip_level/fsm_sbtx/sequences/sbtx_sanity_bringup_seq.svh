`ifndef SBTX_SANITY_BRINGUP_SEQ_SVH
`define SBTX_SANITY_BRINGUP_SEQ_SVH

// T01: Deterministic smoke sequence verifying RESET -> SBINIT bring-up -> post-SBINIT FIFO TX
class sbtx_sanity_bringup_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_sanity_bringup_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_sanity_bringup_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Starting T01: sbtx_sanity_bringup_seq", UVM_LOW)

    // 1. Async reset -> RESET state standby (all 7 outputs == 0 even if Send_Pattern=1)
    send_reset(.n(5));
    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_RESET), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_RESET), .send_pattern(1'b1), .patt_recev(1'b0));

    // 2. Enter SBINIT -> IDLE standby -> Send_Pattern=1 -> Pattern_Operational -> Pattern_Detected (4x)
    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    drive_cycles(.n(30), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
    drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
    wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1000));

    // 3. {SBINIT out of Reset} repeated frames (Out_Reset_Mess=1, Ser_En 64+32 UI, Ser_Done=0)
    repeat (2) begin
      wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));
    end

    // 4. Drop Send_Pattern=0 while OPCODE remains SBINIT -> drain {SBINIT done} via FWFT FIFO
    push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // 5. Switch to post-SBINIT state (MBINIT / ACTIVE) and transmit a post-SBINIT FIFO message
    drive_cycles(.n(4), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));
    push_1phase_msg(.opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_fifo_drain(.opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));

    drive_cycles(.n(5), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_SANITY_BRINGUP_SEQ_SVH
