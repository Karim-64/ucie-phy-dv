`ifndef EG_FULL_UCIE_LIFECYCLE_SEQ_SVH
`define EG_FULL_UCIE_LIFECYCLE_SEQ_SVH

// Full UCIe Link Training Lifecycle & Realistic MB_RX Window Durations
class eg_full_ucie_lifecycle_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_full_ucie_lifecycle_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  // Set full_durations=1 for real UCIe UI counts (1024 / 2048 / 4096 UIs); 0 for fast scaled smoke
  bit full_durations = 1'b1;

  function new(string name = "eg_full_ucie_lifecycle_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned valtrain_fr = full_durations ? 128 : 4; // 1024 UIs
    int unsigned lane_id_fr  = full_durations ? 256 : 4; // 2048 UIs
    int unsigned lfsr_fr     = full_durations ? 512 : 4; // 4096 UIs

    idle_cycles = 3; // >= 3-cycle Sideband gap

    send_reset(4);

    // 1. Bring-Up: _RESET -> _SBINIT -> _MBINIT_*
    drive_cycles(3, .state(_RESET));
    drive_cycles(3, .state(_SBINIT));
    drive_cycles(3, .state(_MBINIT_PARAM));
    drive_cycles(3, .state(_MBINIT_CAL));
    drive_cycles(3, .state(_MBINIT_REPAIRCLK));

    run_bringup_window(_MBINIT_REPAIRVAL,  valtrain_fr); // 1024 UIs
    run_bringup_window(_MBINIT_REVERSALMB, lane_id_fr);  // 2048 UIs

    // _MBINIT_REPAIRMB -> degrade width to lower x8 (3'b001) on Completion
    arm_bringup(_MBINIT_REPAIRMB, 3);
    send_valid_frames(_MBINIT_REPAIRMB, 8);
    update_width(_MBINIT_REPAIRMB, 3'b001, .cd(1'b1));
    drive_cycles(3, .state(_MBINIT_REPAIRMB));

    // 2. MBTRAIN progression
    run_bringup_window(_MBTRAIN_VALVREF,          8);
    run_bringup_window(_MBTRAIN_DATAVREF,         lfsr_fr); // 4096 UIs
    drive_cycles(3, .state(_MBTRAIN_SPEEDIDLE));
    drive_cycles(3, .state(_MBTRAIN_TXSELFCAL));
    drive_cycles(3, .state(_MBTRAIN_RXCLKCAL));
    run_bringup_window(_MBTRAIN_VALTRAINCENTER,   8);
    run_bringup_window(_MBTRAIN_VALTRAINVREF,     8);
    run_bringup_window(_MBTRAIN_DATATRAINCENTER1, 8);
    run_bringup_window(_MBTRAIN_DATATRAINVREF,    8);
    run_bringup_window(_MBTRAIN_RXDESKEW,         8);
    run_bringup_window(_MBTRAIN_DATATRAINCENTER2, 8);
    run_bringup_window(_MBTRAIN_LINKSPEED,        8);

    // _MBTRAIN_REPAIR: update width to upper x8 (3'b010)
    drive_cycles(2, .state(_MBTRAIN_REPAIR));
    update_width(_MBTRAIN_REPAIR, 3'b010);
    drive_cycles(3, .state(_LINKINIT));

    // 3. _ACTIVE (upper x8, 64-UI chunks): Cycle-0 entry + zero-gap B2B + 3-cycle gapped + errored
    run_active_chunk(.frames(8), .use_error(1'b0), .b2b_next(1'b1)); // Cycle-0 entry -> B2B into Chunk 2
    drive_cycles(3, .state(_ACTIVE), .valid(1'b1));
    drive_cycles(4, .state(_ACTIVE), .valid(1'b0));
    send_valid_frames(_ACTIVE, 7);
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .vfe(1'b1));          // Errored chunk end
    drive_cycles(3, .state(_ACTIVE), .valid(1'b0));                  // 3-cycle Thesis MB_TX gap
    run_active_chunk(.frames(8), .use_error(1'b0), .b2b_next(1'b0));
    drive_cycles(3, .state(_ACTIVE), .valid(1'b0));

    // 4. Retrain -> _ACTIVE -> _TRAINERROR -> _RESET -> _ACTIVE (32-UI x16 restored)
    drive_cycles(3, .state(_PHYRETRAIN));
    run_bringup_window(_MBTRAIN_LINKSPEED, 8);
    drive_cycles(3, .state(_LINKINIT));
    run_active_chunk(.frames(8));
    drive_cycles(3, .state(_TRAINERROR));
    drive_cycles(3, .state(_RESET));
    drive_cycles(2, .state(_LINKINIT));
    run_active_chunk(.frames(4)); // 32-UI x16 chunk (width restored by _RESET)

    finish_drain();
  endtask
endclass

`endif // EG_FULL_UCIE_LIFECYCLE_SEQ_SVH
