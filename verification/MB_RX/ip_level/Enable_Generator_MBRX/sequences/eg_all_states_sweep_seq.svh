`ifndef EG_ALL_STATES_SWEEP_SEQ_SVH
`define EG_ALL_STATES_SWEEP_SEQ_SVH

// Exhaustive Base Functional Sweep Across All 32 LTSM_State Encodings
class eg_all_states_sweep_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_all_states_sweep_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_all_states_sweep_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [4:0] valid_train_states[4] = '{
      _MBINIT_REPAIRVAL, _MBTRAIN_VALVREF, _MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF
    };
    logic [4:0] per_lane_states[2] = '{
      _MBINIT_REVERSALMB, _MBINIT_REPAIRMB
    };
    logic [4:0] data_lfsr_states[6] = '{
      _MBTRAIN_DATAVREF, _MBTRAIN_DATATRAINCENTER1, _MBTRAIN_DATATRAINVREF,
      _MBTRAIN_RXDESKEW, _MBTRAIN_DATATRAINCENTER2, _MBTRAIN_LINKSPEED
    };
    logic [4:0] inactive_states[11] = '{
      _SBINIT, _MBINIT_PARAM, _MBINIT_CAL, _MBINIT_REPAIRCLK,
      _MBTRAIN_SPEEDIDLE, _MBTRAIN_TXSELFCAL, _MBTRAIN_RXCLKCAL,
      _MBTRAIN_REPAIR, _LINKINIT, _PHYRETRAIN, _TRAINERROR
    };
    logic [2:0] legal_widths[3] = '{3'b011, 3'b001, 3'b010};

    send_reset(reset_cycles);

    // 1. All 4 VALID_TRAIN states: clean pass (Detec_succ) + error (Valid_Frame_Error)
    foreach (valid_train_states[i]) begin
      run_bringup_window(valid_train_states[i], num_frames, .use_error(1'b0));
      run_bringup_window(valid_train_states[i], num_frames, .use_error(1'b1), .pattern(8'b1101_0000));
    end

    // 2. All 2 PER_LANE_ID states: two back-to-back re-armed tests per state
    foreach (per_lane_states[i]) begin
      run_bringup_window(per_lane_states[i], num_frames);
      run_bringup_window(per_lane_states[i], num_frames);
    end

    // 3. All 6 DATA_LFSR states
    foreach (data_lfsr_states[i]) begin
      run_bringup_window(data_lfsr_states[i], num_frames);
    end

    // 4. _ACTIVE across all 3 legal widths: clean chunk + errored chunk (+ Test_Resp ignored)
    foreach (legal_widths[i]) begin
      int unsigned chunk_frames = (legal_widths[i] == 3'b011) ? 4 : 8;
      update_width(_LINKINIT, legal_widths[i]);
      drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(legal_widths[i]));
      run_active_chunk(.frames(chunk_frames), .use_error(1'b0), .wd(legal_widths[i]));
      drive_cycles(2, .state(_ACTIVE), .valid(1'b0), .wd(legal_widths[i]));
      run_active_chunk(.frames(chunk_frames), .use_error(1'b1), .wd(legal_widths[i]), .tr_in_chunk(1'b1));
      drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    end

    // 5. All 11 defined INACTIVE states + all 7 reserved 5-bit encodings (25..31)
    foreach (inactive_states[i]) begin
      drive_cycles(1, .state(inactive_states[i]), .valid(1'b0));
      send_valid_frames(inactive_states[i], 1);
    end
    for (int unsigned st = 25; st <= 31; st++) begin
      drive_cycles(1, .state(st[4:0]), .valid(1'b0));
      send_valid_frames(st[4:0], 1);
    end

    finish_drain();
  endtask
endclass

`endif // EG_ALL_STATES_SWEEP_SEQ_SVH
