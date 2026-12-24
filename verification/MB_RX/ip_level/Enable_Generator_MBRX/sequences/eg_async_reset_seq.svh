`ifndef EG_ASYNC_RESET_SEQ_SVH
`define EG_ASYNC_RESET_SEQ_SVH

// Asynchronous Hardware Reset (RST_n = 0) at Start & Mid-Sim with Randomized Inputs
class eg_async_reset_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_async_reset_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  int unsigned start_rst_cycles = 10;
  int unsigned mid_rst_cycles   = 4;

  function new(string name = "eg_async_reset_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [4:0] bringup_states[3] = '{_MBINIT_REPAIRVAL, _MBINIT_REVERSALMB, _MBTRAIN_DATAVREF};

    // 1. Start-of-sim hardware reset with randomized inputs (force key states first, then random)
    drive_cycle(.rst_n(1'b0), .state(_ACTIVE),            .valid(1'b1), .wd(3'b011), .wdu(1'b1), .tr(1'b1));
    drive_cycle(.rst_n(1'b0), .state(_MBINIT_REVERSALMB), .valid(1'b1), .wd(3'b001), .tr(1'b1));
    drive_cycle(.rst_n(1'b0), .state(_MBTRAIN_DATAVREF),  .valid(1'b1), .wd(3'b010), .tr(1'b1));
    send_reset(start_rst_cycles, .randomize_inputs(1'b1));

    // 2. Release RST_n = 1: verify clean startup with Valid = 0, then reset and release with Valid = 1
    drive_cycles(2, .state(_LINKINIT), .valid(1'b0));
    send_reset(2);
    drive_cycle(.state(_LINKINIT), .valid(1'b1)); // Valid_Delay was cleared -> Valid_Detected = 1
    drive_cycle(.state(_LINKINIT), .valid(1'b0));

    // 3. Mid-sim reset during degraded (3'b001) and illegal (3'b000) _ACTIVE chunks -> restores 3'b011
    update_width(_LINKINIT, 3'b001);
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(3'b001));
    send_valid_frames(_ACTIVE, 1, 3'b001);
    drive_cycles(2, .state(_ACTIVE), .valid(1'b1), .wd(3'b001)); // T8..T9 mid-chunk
    send_reset(mid_rst_cycles, .randomize_inputs(1'b1));
    // Release into _ACTIVE with Width_Degrade=001 on pin, WDU=0 -> must use restored x16 (3'b011)
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(3'b001));
    run_active_chunk(.frames(4), .wd(3'b001));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Repeat with illegal width 3'b000 before async reset
    update_width(_LINKINIT, 3'b000);
    drive_cycle(.state(_ACTIVE), .valid(1'b1), .wd(3'b000));
    send_reset(mid_rst_cycles, .randomize_inputs(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(3'b000));
    run_active_chunk(.frames(4), .wd(3'b000));

    // 4. Mid-sim reset during active Bring-Up windows -> must clear Chunk_Marker & Test_Resp_latched
    foreach (bringup_states[i]) begin
      drive_cycles(1, .state(bringup_states[i]), .valid(1'b0));
      arm_bringup(bringup_states[i], 2);
      send_valid_frames(bringup_states[i], 1);
      send_reset(mid_rst_cycles, .randomize_inputs(1'b1));
      // Return to same state with Test_Resp = 0 -> enables must stay 0
      drive_cycles(1, .state(bringup_states[i]), .valid(1'b0));
      send_valid_frames(bringup_states[i], 1);
    end

    // 5. Mid-sim reset during armed-idle Bring-Up -> must clear arming
    drive_cycles(1, .state(_MBTRAIN_VALVREF), .valid(1'b0));
    drive_cycle(.state(_MBTRAIN_VALVREF), .valid(1'b0), .tr(1'b1));
    send_reset(1, .randomize_inputs(1'b1));
    drive_cycles(1, .state(_MBTRAIN_VALVREF), .valid(1'b0));
    send_valid_frames(_MBTRAIN_VALVREF, 1);

    finish_drain();
  endtask
endclass

`endif // EG_ASYNC_RESET_SEQ_SVH
