`ifndef EG_PROTOCOL_RESET_SEQ_SVH
`define EG_PROTOCOL_RESET_SEQ_SVH

// Protocol Reset State (LTSM_State = _RESET, RST_n = 1) at Start & Mid-Sim
class eg_protocol_reset_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_protocol_reset_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  int unsigned proto_rst_cycles = 10;

  function new(string name = "eg_protocol_reset_seq");
    super.new(name);
  endfunction

  task drive_random_proto_reset(int unsigned n);
    repeat (n) begin
      Enable_Generator_MBRX_sequence_item req;
      req = Enable_Generator_MBRX_sequence_item::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { RST_n == 1'b1; LTSM_State == _RESET; })
        `uvm_fatal(get_type_name(), "Randomization failed during _RESET")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end
  endtask

  virtual task body();
    send_reset(reset_cycles);

    // 1. Start-of-sim _RESET with randomized inputs (including explicit Valid 0->1, Test_Resp=1, WDU=1)
    drive_cycle(.state(_RESET), .valid(1'b0), .wd(3'b001), .wdu(1'b1), .tr(1'b1));
    drive_cycle(.state(_RESET), .valid(1'b1), .wd(3'b010), .wdu(1'b1), .tr(1'b1));
    drive_random_proto_reset(proto_rst_cycles);

    // Exit _RESET with Valid = 0 -> Test_Resp pulsed during _RESET must NOT arm Bring-Up
    drive_cycle(.state(_RESET), .valid(1'b0), .tr(1'b1));
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    send_valid_frames(_MBINIT_REPAIRVAL, 1);

    // Exit _RESET with Valid = 1 -> Valid_Delay tracked Valid = 1, so no rising edge on _ACTIVE entry
    drive_cycle(.state(_RESET),  .valid(1'b1));
    drive_cycles(2, .state(_ACTIVE), .valid(1'b1));
    drive_cycle(.state(_ACTIVE), .valid(1'b0));

    // 3. Mid-sim _RESET from degraded (3'b010) and illegal (3'b101) _ACTIVE -> restores 3'b011 even with WDU=1
    update_width(_LINKINIT, 3'b010);
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    send_valid_frames(_ACTIVE, 1, 3'b010);
    drive_cycle(.state(_RESET), .valid(1'b0), .wd(3'b001), .wdu(1'b1));
    drive_cycle(.state(_RESET), .valid(1'b1), .wd(3'b001), .wdu(1'b1));
    drive_cycle(.state(_RESET), .valid(1'b0), .wd(3'b001), .wdu(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(3'b001));
    run_active_chunk(.frames(4), .wd(3'b001)); // must run as x16 (3'b011)
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    update_width(_LINKINIT, 3'b101);
    drive_cycle(.state(_ACTIVE), .valid(1'b1));
    drive_cycles(2, .state(_RESET), .valid(1'b0), .wd(3'b101), .wdu(1'b1));
    run_active_chunk(.frames(4), .wd(3'b101)); // restored to x16

    // 4. Mid-sim _RESET from armed/active Bring-Up (with Test_Resp = 1 during _RESET) -> stays unarmed
    drive_cycles(1, .state(_MBTRAIN_DATAVREF), .valid(1'b0));
    arm_bringup(_MBTRAIN_DATAVREF, 2);
    send_valid_frames(_MBTRAIN_DATAVREF, 1);
    drive_cycles(2, .state(_RESET), .valid(1'b0), .tr(1'b1));
    drive_cycles(1, .state(_MBTRAIN_DATAVREF), .valid(1'b0));
    send_valid_frames(_MBTRAIN_DATAVREF, 1);

    finish_drain();
  endtask
endclass

`endif // EG_PROTOCOL_RESET_SEQ_SVH
