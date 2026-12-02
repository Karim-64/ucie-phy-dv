`ifndef VALID_CHECKER_MBRX_COVERAGE_SVH
`define VALID_CHECKER_MBRX_COVERAGE_SVH

// 1. Declare unique suffixes for each analysis imp port OUTSIDE the class
`uvm_analysis_imp_decl(_vc)

class valid_checker_mbrx_coverage extends uvm_component;
  `uvm_component_utils(valid_checker_mbrx_coverage)

  // 2. Instantiate one analysis implementation port per connected agent
  uvm_analysis_imp_vc#(valid_checker_mbrx_VC_sequence_item, valid_checker_mbrx_coverage) vc_imp;

  // Local handles to hold the latest transactions for sampling
  valid_checker_mbrx_VC_sequence_item vc_item;

  // Synchronization flags so sampling occurs once per clock cycle after all monitors write
  bit vc_valid;

  // TODO: Shadow state / helper variables for temporal scenarios

  // ===========================================================================
  // VC interface coverage (generic, one coverpoint per signal)
  // TODO: replace / extend with scenario covergroups (iff gates, crosses, transitions)
  // ===========================================================================
  
  covergroup cg_vc;
    option.per_instance = 1;

    // =========================================================
    // Basic Signal Coverage
    // =========================================================

    cp_rst_n: coverpoint vc_item.rst_n {
      bins reset_active = {0};
      bins reset_released = {1};
    }

    cp_ltsm_state: coverpoint vc_item.ltsm_state {
      bins active = {_ACTIVE};

      bins mbinit_repairval = {_MBINIT_REPAIRVAL};

      bins mbtrain = {
        _MBTRAIN_VALVREF,
        _MBTRAIN_VALTRAINCENTER,
        _MBTRAIN_VALTRAINVREF
      };

      bins other_states = {
        _RESET,
        _SBINIT,
        _TRAINERROR,
        _PHYRETRAIN,
        _LINKINIT,
        _MBTRAIN_REPAIR,
        _MBTRAIN_LINKSPEED,
        _MBTRAIN_DATATRAINCENTER2,
        _MBTRAIN_RXDESKEW,
        _MBTRAIN_DATATRAINVREF,
        _MBTRAIN_DATATRAINCENTER1,
        _MBTRAIN_RXCLKCAL,
        _MBTRAIN_TXSELFCAL,
        _MBTRAIN_SPEEDIDLE,
        _MBTRAIN_DATAVREF,
        _MBINIT_REPAIRMB,
        _MBINIT_REVERSALMB,
        _MBINIT_REPAIRCLK,
        _MBINIT_CAL,
        _MBINIT_PARAM
      };
    }

    cp_sampled_bit: coverpoint vc_item.sampled_bit {
      bins zero = {0};
      bins one  = {1};
    }

    cp_valid_en: coverpoint vc_item.valid_en {
      bins disabled = {0};
      bins enabled  = {1};
    }

    cp_width_degrade_update: coverpoint vc_item.width_degrade_update {
      bins no_update = {0};
      bins update    = {1};
    }

    cp_width_degrade: coverpoint vc_item.width_degrade {
      bins width_0 = {3'b000};
      bins width_1 = {3'b001};
      bins width_2 = {3'b010};
      bins width_3 = {3'b011};

      bins invalid_widths = {[3'b100:3'b111]};
    }

    cp_error_threshold: coverpoint vc_item.error_threshold {
      bins threshold_low    = {[0:63]};
      bins threshold_medium = {[64:127]};
      bins threshold_high   = {[128:191]};
      bins threshold_max    = {[192:255]};
    }

    // =========================================================
    // Output Coverage
    // =========================================================

    cp_seq_done: coverpoint vc_item.seq_done {
      bins not_done = {0};
      bins done     = {1};
    }

    cp_detec_succ: coverpoint vc_item.detec_succ {
      bins not_detected = {0};
      bins detected     = {1};
    }

    cp_valid_frame_error: coverpoint vc_item.valid_frame_error {
      bins no_error = {0};
      bins error    = {1};
    }

    // Chunk outputs: 00 = no result, 10 = error-free,
    // 01 = errored, 11 = illegal.
    cp_chunk_status: coverpoint {
      vc_item.chunk_error_free,
      vc_item.chunk_errored
    } {
      bins no_result  = {2'b00};
      bins error_free = {2'b10};
      bins errored    = {2'b01};

      illegal_bins both_asserted = {2'b11};
    }

    // Detection result outputs should not be asserted together.
    cp_detection_status: coverpoint {
      vc_item.detec_succ,
      vc_item.valid_frame_error
    } {
      bins no_result = {2'b00};
      bins success   = {2'b10};
      bins failure   = {2'b01};

      illegal_bins both_asserted = {2'b11};
    }

    // =========================================================
    // Cross Coverage
    // =========================================================

    // Valid_EN behavior in each LTSM state.
    cross_state_valid_en:
      cross cp_ltsm_state, cp_valid_en;

    // Width update behavior in each LTSM state.
    cross_state_width_update:
      cross cp_ltsm_state, cp_width_degrade_update;

    // All width encodings exercised with Valid_EN enabled.
    cross_width_valid_en:
      cross cp_width_degrade, cp_valid_en;

    // Sequence completion behavior in each state.
    cross_state_seq_done:
      cross cp_ltsm_state, cp_seq_done;

    // Chunk results should be exercised with different input conditions.
    cross_state_chunk_status: cross cp_ltsm_state, cp_chunk_status {
      ignore_bins other_states_chunks = binsof(cp_ltsm_state.other_states);
    }

    // Detection results across different MBTRAIN states.
    cross_state_detection: cross cp_ltsm_state, cp_detection_status {
      ignore_bins active_detection = binsof(cp_ltsm_state.active) && (binsof(cp_detection_status.success) ||
                                                                      binsof(cp_detection_status.failure));
    }

    // Check behavior for both sampled bit values while enabled.
    cross_sampled_bit_valid:
      cross cp_sampled_bit, cp_valid_en;

  endgroup


  // ===========================================================================
  // Constructor & Build Phase
  // ===========================================================================
  function new(string name = "valid_checker_mbrx_coverage", uvm_component parent = null);
    super.new(name, parent);
    cg_vc = new();
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    vc_imp = new("vc_imp", this);
    vc_item = valid_checker_mbrx_VC_sequence_item::type_id::create("vc_item");
  endfunction

  // ===========================================================================
  // Monitor Write Callbacks & Cycle-Aligned Sampling
  // ===========================================================================
  virtual function void write_vc(valid_checker_mbrx_VC_sequence_item t);
    vc_item = t;
    vc_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  // True once every connected monitor has written its item for the current cycle
  virtual function bit all_valid();
    return vc_valid;
  endfunction

  // Samples all covergroups for the current clock edge, then advances the shadow state
  virtual function void sample_and_advance();
    vc_valid = 1'b0;

    // 1. Sample all covergroups using the current cycle items
    cg_vc.sample();

    // 2. Advance shadow state for the next cycle
    update_state();
  endfunction

  virtual function void update_state();
    // TODO: Update shadow state variables used by temporal coverage
  endfunction
endclass

`endif // VALID_CHECKER_MBRX_COVERAGE_SVH
