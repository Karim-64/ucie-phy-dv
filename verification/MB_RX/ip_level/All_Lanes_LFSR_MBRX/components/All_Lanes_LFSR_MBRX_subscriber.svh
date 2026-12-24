`ifndef ALL_LANES_LFSR_MBRX_SUBSCRIBER_SVH
`define ALL_LANES_LFSR_MBRX_SUBSCRIBER_SVH

class All_Lanes_LFSR_MBRX_subscriber extends uvm_subscriber #(All_Lanes_LFSR_MBRX_sequence_item);
  `uvm_component_utils(All_Lanes_LFSR_MBRX_subscriber)

  // Handle to the transaction currently being sampled.
  All_Lanes_LFSR_MBRX_sequence_item cov_tr;

  // Lightweight protocol-tracking state for temporal / edge-case coverage
  LTSM_states prev_opcode;
  logic       prev_en;
  logic       prev_sel3;
  bit         post_rst_sync;
  int         mbtrain_ui_cnt;
  bit         in_mbtrain_test;
  bit         after_4k_rollover;

  // Per-sample context flags evaluated before sample()
  bit         is_post_rst_cycle;
  bit         opcode_is_nonzero;
  bit         opcode_changed;
  bit         sel3_toggled;
  bit         mbtrain_event_valid;
  bit [1:0]   mbtrain_event;
  bit [1:0]   mbtrain_b2b_event;

  // ---------------------------------------------------------------------
  // Functional Coverage (UCIe + Thesis LFSR Specification)
  // ---------------------------------------------------------------------
  covergroup All_Lanes_LFSR_MBRX_cg;
    option.per_instance = 1;

    // -------------------------------------------------------------------
    // 1. Primary Control & Reset Coverpoints (value bins separated from
    //    transitions so QuestaSim crosses only value bins)
    // -------------------------------------------------------------------
    cp_RST_n: coverpoint cov_tr.RST_n {
      bins reset_asserted   = {1'b0};
      bins reset_deasserted = {1'b1};
    }

    cp_RST_n_trans: coverpoint cov_tr.RST_n {
      bins rst_release  = (1'b0 => 1'b1);
      bins rst_reassert = (1'b1 => 1'b0);
    }

    cp_EN: coverpoint cov_tr.EN {
      bins disabled = {1'b0};
      bins enabled  = {1'b1};
    }

    cp_EN_trans: coverpoint cov_tr.EN {
      bins en_rise = (1'b0 => 1'b1);
      bins en_fall = (1'b1 => 1'b0);
    }

    cp_SEL_3: coverpoint cov_tr.SEL_3 {
      bins active_mode  = {1'b0};
      bins mbtrain_mode = {1'b1};
    }

    cp_SEL_3_trans: coverpoint cov_tr.SEL_3 {
      bins sel_0_to_1 = (1'b0 => 1'b1);
      bins sel_1_to_0 = (1'b1 => 1'b0);
    }

    // -------------------------------------------------------------------
    // 2. LTSM Opcode_Synch Coverpoints (grouped for cross + full per-state)
    // -------------------------------------------------------------------
    cp_Opcode_Synch: coverpoint 5'(cov_tr.Opcode_Synch) iff (cov_tr.RST_n === 1'b1) {
      bins reset_state    = {5'b00000};               // _RESET
      bins sbinit         = {5'b00001};               // _SBINIT
      bins mbinit_states  = {[5'b00010 : 5'b00111]};  // _MBINIT_PARAM .. _MBINIT_REPAIRMB
      bins mbtrain_states = {[5'b01000 : 5'b10100]};  // _MBTRAIN_VALVREF .. _MBTRAIN_REPAIR
      bins linkinit       = {5'b10101};               // _LINKINIT
      bins active_state   = {5'b10110};               // _ACTIVE
      bins retrain_err    = {5'b10111, 5'b11000};     // _PHYRETRAIN, _TRAINERROR
      bins reserved       = {[5'b11001 : 5'b11111]};  // Unmapped / reserved opcodes
    }

    cp_Opcode_all_values: coverpoint 5'(cov_tr.Opcode_Synch) iff (cov_tr.RST_n === 1'b1) {
      bins valid_ltsm[]  = {[5'd0 : 5'd24]};
      bins reserved_ltsm = {[5'd25 : 5'd31]};
    }

    // -------------------------------------------------------------------
    // 3. Data Path Pattern Coverpoints
    // -------------------------------------------------------------------
    cp_Data_In: coverpoint cov_tr.Data_In iff (cov_tr.RST_n === 1'b1) {
      bins all_zeros  = {16'h0000};
      bins all_ones   = {16'hFFFF};
      bins alt_5555   = {16'h5555};
      bins alt_AAAA   = {16'hAAAA};
      bins low_range  = {[16'h0001 : 16'h5554]};
      bins mid_range  = {[16'h5556 : 16'hAAA9]};
      bins high_range = {[16'hAAAB : 16'hFFFE]};
    }

    cp_Data_Out: coverpoint cov_tr.Data_Out iff (cov_tr.RST_n === 1'b1) {
      bins all_zeros   = {16'h0000};
      bins all_ones    = {16'hFFFF};
      bins non_trivial = {[16'h0001 : 16'hFFFE]};
    }

    // -------------------------------------------------------------------
    // 4. Protocol Edge-Case & Bug-Trigger Coverpoints (Spec Sections 4 & 5)
    // -------------------------------------------------------------------
    cp_opcode_change: coverpoint opcode_changed iff (cov_tr.RST_n === 1'b1 && post_rst_sync) {
      bins same_opcode = {1'b0};
      bins changed     = {1'b1};
    }

    cp_post_rst_opcode: coverpoint opcode_is_nonzero iff (is_post_rst_cycle) {
      bins zero_opcode    = {1'b0}; // Legal post-reset with Opcode_Synch == 0
      bins nonzero_opcode = {1'b1}; // Post-reset with Opcode_Synch != 0 (Bug #2B when EN=1)
    }

    cp_sel3_midstream_toggle: coverpoint sel3_toggled
        iff (cov_tr.RST_n === 1'b1 && post_rst_sync && cov_tr.EN === 1'b1 && prev_en === 1'b1 && !opcode_changed) {
      bins hold    = {1'b0};
      bins toggled = {1'b1}; // Mid-stream SEL_3 toggle while EN=1 constant
    }

    cp_mbtrain_event: coverpoint mbtrain_event iff (mbtrain_event_valid) {
      bins ui_start     = {2'd0}; // UI 0 of MBTRAIN 4K-UI test
      bins ui_mid       = {2'd1}; // UI 1..4094
      bins ui_4096_end  = {2'd2}; // Final 4096th UI (index 4095)
      bins abort_or_gap = {2'd3}; // EN=0 drop during MBTRAIN test (High Bug #1 abort/gap)
    }

    cp_mbtrain_b2b: coverpoint mbtrain_b2b_event iff (cov_tr.RST_n === 1'b1 && after_4k_rollover) {
      bins zero_gap_next_test    = {2'd0}; // Immediate 4096 -> next 4K test (High Bug #1)
      bins gapped_or_mode_switch = {2'd1}; // EN=0 gap or SEL_3=0 after 4K completion
      bins state_exit            = {2'd2}; // Opcode_Synch changed after 4K completion
    }

    // -------------------------------------------------------------------
    // 5. Cross Coverage
    // -------------------------------------------------------------------
    // All 8 combinations of {RST_n, EN, SEL_3} (reset combinational + 4 normal modes, incl. Bug #3)
    cx_rst_en_sel3: cross cp_RST_n, cp_EN, cp_SEL_3;

    // Data_In patterns across all 4 {EN, SEL_3} modes (verifies non-zero Data_In on EN=0, SEL_3=1)
    cx_en_sel3_datain: cross cp_EN, cp_SEL_3, cp_Data_In;

    // Operating modes across all LTSM state groups (including reserved opcodes)
    cx_opcode_mode: cross cp_Opcode_Synch, cp_EN, cp_SEL_3;

    // Mid-stream Opcode_Synch transitions with EN=0 (legal) vs EN=1 (High Bug #2A)
    cx_opcode_chg_mode: cross cp_opcode_change, cp_EN, cp_SEL_3;

    // First cycle after RST_n release: Opcode==0 vs !=0 crossed with EN=0 vs EN=1 (High Bug #2B)
    cx_post_rst_en: cross cp_post_rst_opcode, cp_EN;
  endgroup : All_Lanes_LFSR_MBRX_cg

  function new(string name = "All_Lanes_LFSR_MBRX_subscriber", uvm_component parent = null);
    super.new(name, parent);
    All_Lanes_LFSR_MBRX_cg = new();
  endfunction : new

  function void write(All_Lanes_LFSR_MBRX_sequence_item t);
    if (t == null) begin
      `uvm_error("ALL_LANES_LFSR_MBRX_COV", "Received a null transaction")
      return;
    end

    cov_tr = t;

    // Compute pre-sample protocol context flags
    is_post_rst_cycle = (t.RST_n === 1'b1 && !post_rst_sync);
    opcode_is_nonzero = (t.Opcode_Synch !== _RESET);
    opcode_changed    = (t.RST_n === 1'b1 && post_rst_sync && (t.Opcode_Synch !== prev_opcode));
    sel3_toggled      = (t.RST_n === 1'b1 && post_rst_sync && t.EN === 1'b1 && prev_en === 1'b1 &&
                         !opcode_changed && (t.SEL_3 !== prev_sel3));

    if (t.RST_n === 1'b0 || opcode_changed) begin
      mbtrain_ui_cnt  = 0;
      in_mbtrain_test = 1'b0;
    end

    // Classify MBTRAIN 4K-UI lifecycle event
    mbtrain_event_valid = 1'b0;
    if (t.RST_n === 1'b1) begin
      if (t.EN === 1'b1 && t.SEL_3 === 1'b1) begin
        mbtrain_event_valid = 1'b1;
        if (mbtrain_ui_cnt == 0)
          mbtrain_event = 2'd0;
        else if (mbtrain_ui_cnt == 4095)
          mbtrain_event = 2'd2;
        else
          mbtrain_event = 2'd1;
      end else if (t.EN === 1'b0 && in_mbtrain_test) begin
        mbtrain_event_valid = 1'b1;
        mbtrain_event       = 2'd3;
      end
    end

    // Classify post-4K-rollover transition
    if (after_4k_rollover && t.RST_n === 1'b1) begin
      if (opcode_changed)
        mbtrain_b2b_event = 2'd2;
      else if (t.EN === 1'b1 && t.SEL_3 === 1'b1)
        mbtrain_b2b_event = 2'd0;
      else
        mbtrain_b2b_event = 2'd1;
    end

    All_Lanes_LFSR_MBRX_cg.sample();

    // Update post-edge tracking state for the next cycle
    after_4k_rollover = 1'b0;

    if (t.RST_n === 1'b0) begin
      post_rst_sync   = 1'b0;
      mbtrain_ui_cnt  = 0;
      in_mbtrain_test = 1'b0;
    end else begin
      if (!post_rst_sync || opcode_changed) begin
        prev_opcode   = t.Opcode_Synch;
        post_rst_sync = 1'b1;
      end

      if (t.EN === 1'b1) begin
        if (t.SEL_3 === 1'b1) begin
          in_mbtrain_test = 1'b1;
          if (mbtrain_ui_cnt == 4095) begin
            mbtrain_ui_cnt    = 0;
            after_4k_rollover = 1'b1;
          end else begin
            mbtrain_ui_cnt++;
          end
        end else if (t.SEL_3 === 1'b0) begin
          in_mbtrain_test = 1'b0;
          mbtrain_ui_cnt  = 0;
        end
      end else if (t.EN === 1'b0 && (in_mbtrain_test || t.SEL_3 === 1'b1)) begin
        mbtrain_ui_cnt  = 0;
        in_mbtrain_test = 1'b0;
      end
    end

    prev_en   = t.EN;
    prev_sel3 = t.SEL_3;
  endfunction : write

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info(get_type_name(),
      $sformatf("Functional Coverage (All_Lanes_LFSR_MBRX_cg): %0.2f%%",
        All_Lanes_LFSR_MBRX_cg.get_inst_coverage()),
      UVM_LOW)
  endfunction : report_phase

endclass : All_Lanes_LFSR_MBRX_subscriber

`endif // ALL_LANES_LFSR_MBRX_SUBSCRIBER_SVH
