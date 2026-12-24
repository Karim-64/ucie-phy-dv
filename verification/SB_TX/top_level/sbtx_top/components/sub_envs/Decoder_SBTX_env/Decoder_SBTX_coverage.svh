`ifndef DECODER_SBTX_COVERAGE_SVH
`define DECODER_SBTX_COVERAGE_SVH

// 1. Declare unique suffixes for each analysis imp port OUTSIDE the class
`uvm_analysis_imp_decl(_control)
`uvm_analysis_imp_decl(_top_ctrl)
`uvm_analysis_imp_decl(_fifo)
`uvm_analysis_imp_decl(_fifo_src)
`uvm_analysis_imp_decl(_uirb)
`uvm_analysis_imp_decl(_pe)
`uvm_analysis_imp_decl(_pe_d2d)
`uvm_analysis_imp_decl(_demux)

class Decoder_SBTX_coverage extends uvm_component;
  `uvm_component_utils(Decoder_SBTX_coverage)

  // 2. Instantiate one analysis implementation port per connected agent
  uvm_analysis_imp_control#(Decoder_SBTX_control_sequence_item, Decoder_SBTX_coverage) control_imp;
  uvm_analysis_imp_top_ctrl#(sbtx_top_ctrl_sequence_item, Decoder_SBTX_coverage)       top_ctrl_imp;
  uvm_analysis_imp_fifo#(Decoder_SBTX_fifo_sequence_item, Decoder_SBTX_coverage)       fifo_imp;
  uvm_analysis_imp_fifo_src#(FIFO_SBTX_sequence_item, Decoder_SBTX_coverage)           fifo_src_imp;
  uvm_analysis_imp_uirb#(Decoder_SBTX_uirb_sequence_item, Decoder_SBTX_coverage)       uirb_imp;
  uvm_analysis_imp_pe#(Decoder_SBTX_pe_sequence_item, Decoder_SBTX_coverage)           pe_imp;
  uvm_analysis_imp_pe_d2d#(pe_sbtx_D2D_sequence_item, Decoder_SBTX_coverage)           pe_d2d_imp;
  uvm_analysis_imp_demux#(Decoder_SBTX_demux_sequence_item, Decoder_SBTX_coverage)     demux_imp;

  // Local handles to hold the latest transactions for sampling
  Decoder_SBTX_control_sequence_item control_item;
  Decoder_SBTX_fifo_sequence_item    fifo_item;
  FIFO_SBTX_sequence_item            fifo_src_item;
  Decoder_SBTX_uirb_sequence_item    uirb_item;
  Decoder_SBTX_pe_sequence_item      pe_item;
  pe_sbtx_D2D_sequence_item          pe_d2d_item;
  Decoder_SBTX_demux_sequence_item   demux_item;

  // Synchronization flags so sampling occurs once per clock cycle after all monitors write
  bit control_valid;
  bit fifo_valid;
  bit fifo_src_valid;
  bit uirb_valid;
  bit pe_valid;
  bit pe_d2d_valid;
  bit demux_valid;

  // Skip initial uninitialized cycle (mirrors Decoder_SBTX_scoreboard)
  bit first_cycle_skipped;

  // Black-box transaction classification (derived strictly from external port handshakes)
  typedef enum int {
    TX_IDLE,
    TX_D2D,
    TX_LOCAL_RAR_RD,
    TX_LOCAL_RAR_WR,
    TX_NON_ACTIVE_UR,
    TX_NON_ACTIVE_DISCARD
  } tx_kind_e;

  typedef enum int {
    PH_IDLE,
    PH_ACTIVE_HDR,
    PH_NON_ACTIVE_B1,
    PH_NON_ACTIVE_UR_B2,
    PH_NON_ACTIVE_DISC_B2,
    PH_PE_WAIT,
    PH_D2D_DATA,
    PH_LOCAL_WR_DATA,
    PH_UIRB_WAIT,
    PH_UIRB_RD_DATA
  } bb_phase_e;

  // Black-box sequential protocol tracking state
  bb_phase_e   tx_phase;
  tx_kind_e    tx_kind, cur_tx_kind, prev_tx_kind;
  bit          pe_has_data;
  bit          uirb_is_wr;
  bit          uirb_done_seen;
  bit          just_finished_wr_cmpl;
  bit          prev_rst_n;
  int unsigned rst_pulse_cnt;
  int unsigned pe_hold_cnt;
  int unsigned uirb_wait_cnt;

  // Combinational external-port decoded fields (computed before sampling)
  sb_rar_hdr_s  rx_hdr;
  sb_cmpl_hdr_s cmpl_out;

  // External-port beat qualifiers for current cycle
  bit d2d_hdr_beat;
  bit local_rar_rd_hdr_beat;
  bit local_rar_rd_cmpl_hdr;
  bit local_rar_wr_hdr_beat;
  bit local_rar_wr_cmpl_hdr;
  bit non_active_ur_beat1;
  bit non_active_discard_beat1;

  int unsigned d2d_pkt_cls;
  int unsigned discard_pkt_cls;
  int unsigned bundle_pkt_kind;
  int unsigned sanity_flow_kind;

  // ===========================================================================
  // 1. Sanity vsequence coverage (Decoder_SBTX_sanity_vseq)
  // ===========================================================================
  covergroup cg_sanity;
    option.per_instance = 1;

    cp_reset_release: coverpoint control_item.rst_n {
      bins rst_release = (1'b0 => 1'b1);
    }
    cp_sanity_flows: coverpoint sanity_flow_kind iff (control_item.rst_n === 1'b1 && control_item.state === ACTIVE) {
      bins remote_d2d_1word = {0};
      bins local_rar_rd_32b = {1};
      bins local_rar_wr     = {2};
    }
    cp_empty_gap: coverpoint fifo_item.empty_flag iff (control_item.rst_n === 1'b1) {
      bins go_empty     = (1'b0 => 1'b1);
      bins go_non_empty = (1'b1 => 1'b0);
    }
  endgroup

  // ===========================================================================
  // 2. Local RAR Read vsequence coverage (Decoder_SBTX_local_rar_read_vseq)
  // ===========================================================================
  covergroup cg_local_rar_read;
    option.per_instance = 1;

    cp_read_size: coverpoint fifo_item.reg_acc_data_marker_out
      iff (control_item.rst_n === 1'b1 && local_rar_rd_hdr_beat) {
      bins rd_32b = {1'b0};
      bins rd_64b = {1'b1};
    }
    cp_uirb_rd_en: coverpoint uirb_item.uirb_rd_en
      iff (control_item.rst_n === 1'b1 && local_rar_rd_hdr_beat) {
      bins asserted = {1'b1};
    }
    cp_rd_addr_range: coverpoint uirb_item.uirb_addr
      iff (control_item.rst_n === 1'b1 && local_rar_rd_hdr_beat) {
      bins q0 = {[24'h00_0000:24'h3F_FFFF]};
      bins q1 = {[24'h40_0000:24'h7F_FFFF]};
      bins q2 = {[24'h80_0000:24'hBF_FFFF]};
      bins q3 = {[24'hC0_0000:24'hFF_FFFF]};
    }
    cp_cmpl_opcode: coverpoint cmpl_out.opcode
      iff (control_item.rst_n === 1'b1 && local_rar_rd_cmpl_hdr) {
      bins cmpl_32b = {SB_CMPL_WITH_32B_DATA};
      bins cmpl_64b = {SB_CMPL_WITH_64B_DATA};
    }
    cp_cmpl_status_cr: coverpoint {cmpl_out.status, cmpl_out.rsvd2[2]}
      iff (control_item.rst_n === 1'b1 && local_rar_rd_cmpl_hdr) {
      bins sc_cr0 = {{SC, 1'b0}};
    }
    cp_cmpl_dp: coverpoint cmpl_out.dp
      iff (control_item.rst_n === 1'b1 && local_rar_rd_cmpl_hdr) {
      bins dp_0 = {1'b0};
      bins dp_1 = {1'b1};
    }
    cp_resp_data_sel: coverpoint demux_item.sel
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_UIRB_RD_DATA) {
      bins to_cdc = {2'b10};
    }
    cx_size_x_dp: cross cp_cmpl_opcode, cp_cmpl_dp;
  endgroup

  // ===========================================================================
  // 3. Local RAR Write vsequence coverage (Decoder_SBTX_local_rar_write_vseq)
  // ===========================================================================
  covergroup cg_local_rar_write;
    option.per_instance = 1;

    cp_wr_opcode: coverpoint rx_hdr.opcode
      iff (control_item.rst_n === 1'b1 && local_rar_wr_hdr_beat) {
      bins wr_32b = {SB_MEM_WR_32B, SB_CFG_WR_32B};
      bins wr_64b = {SB_MEM_WR_64B, SB_CFG_WR_64B};
    }
    cp_wr_hdr_rd_en: coverpoint fifo_item.rd_en
      iff (control_item.rst_n === 1'b1 && local_rar_wr_hdr_beat) {
      bins pop_payload = {1'b1};
    }
    cp_uirb_wr_en_sel: coverpoint {uirb_item.uirb_wr_en, demux_item.sel}
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_LOCAL_WR_DATA && uirb_item.uirb_wr_en === 1'b1) {
      bins wr_to_uirb = {{1'b1, 2'b00}};
    }
    cp_uirb_be: coverpoint uirb_item.uirb_be
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_LOCAL_WR_DATA && uirb_item.uirb_wr_en === 1'b1) {
      bins lo_range  = {[8'h00:8'h3F]};
      bins mid_range = {[8'h40:8'hBF]};
      bins hi_range  = {[8'hC0:8'hFF]};
    }
    cp_wr_cmpl: coverpoint {cmpl_out.opcode, cmpl_out.dp, demux_item.sel}
      iff (control_item.rst_n === 1'b1 && local_rar_wr_cmpl_hdr) {
      bins cmpl_no_data_ok = {{SB_CMPL_NO_DATA, 1'b0, 2'b10}};
    }
    cp_wr_skip_resp_data: coverpoint (control_item.rst_n === 1'b1 && just_finished_wr_cmpl && demux_item.sel === 2'b00) {
      bins skipped = {1'b1};
    }
  endgroup

  // ===========================================================================
  // 4. Active D2D Forward vsequence coverage (Decoder_SBTX_active_d2d_forward_vseq)
  // ===========================================================================
  covergroup cg_active_d2d_forward;
    option.per_instance = 1;

    cp_pkt_class: coverpoint d2d_pkt_cls
      iff (control_item.rst_n === 1'b1 && d2d_hdr_beat) {
      bins remote_rar = {0};
      bins sb_msg     = {1};
      bins completion = {2};
    }
    cp_has_data: coverpoint pe_item.data_marker
      iff (control_item.rst_n === 1'b1 && d2d_hdr_beat) {
      bins no_data   = {1'b0};
      bins with_data = {1'b1};
    }
    cp_pe_route: coverpoint {demux_item.sel, pe_item.d2d_en}
      iff (control_item.rst_n === 1'b1 && d2d_hdr_beat) {
      bins to_pe = {{2'b01, 1'b1}};
    }
    cp_d2d_data_route: coverpoint demux_item.sel
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_D2D_DATA) {
      bins data_to_pe = {2'b01};
    }
    cx_pkt_class_x_data: cross cp_pkt_class, cp_has_data;
  endgroup

  // ===========================================================================
  // 5. Non-Active Remote RAR UR coverage (Decoder_SBTX_non_active_remote_rar_ur_vseq)
  // ===========================================================================
  covergroup cg_non_active_remote_rar_ur;
    option.per_instance = 1;

    cp_non_active_state: coverpoint control_item.state
      iff (control_item.rst_n === 1'b1 && non_active_ur_beat1) {
      bins non_active[] = {RESET, SBINIT, MBINIT, MBTRAIN, LINKINIT, PHYRETRAIN, TRAINERROR};
    }
    cp_ur_pstop: coverpoint control_item.progress_stop
      iff (control_item.rst_n === 1'b1 && non_active_ur_beat1) {
      bins pstop_0 = {1'b0};
      bins pstop_1 = {1'b1};
    }
    cp_ur_has_data: coverpoint fifo_item.data_marker_out
      iff (control_item.rst_n === 1'b1 && non_active_ur_beat1) {
      bins no_data   = {1'b0};
      bins with_data = {1'b1};
    }
    cp_ur_t1_hdr: coverpoint {demux_item.sel, demux_item.credit, cmpl_out.opcode, cmpl_out.status, cmpl_out.rsvd2[2]}
      iff (control_item.rst_n === 1'b1 && non_active_ur_beat1) {
      bins ur_hdr_ok = {{2'b10, 1'b1, SB_CMPL_WITH_64B_DATA, UR, 1'b1}};
    }
    cp_ur_t1_rd_en: coverpoint fifo_item.rd_en
      iff (control_item.rst_n === 1'b1 && non_active_ur_beat1) {
      bins no_pop   = {1'b0};
      bins pop_data = {1'b1};
    }
    cp_ur_t2_sel: coverpoint demux_item.sel
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_NON_ACTIVE_UR_B2) {
      bins orig_hdr_to_cdc = {2'b10};
    }
    cx_ur_data_x_pstop: cross cp_ur_has_data, cp_ur_pstop;
  endgroup

  // ===========================================================================
  // 6. Non-Active Discard coverage (Decoder_SBTX_non_active_discard_vseq)
  // ===========================================================================
  covergroup cg_non_active_discard;
    option.per_instance = 1;

    cp_discard_class: coverpoint discard_pkt_cls
      iff (control_item.rst_n === 1'b1 && non_active_discard_beat1) {
      bins local_rar  = {0};
      bins sb_msg     = {1};
      bins completion = {2};
    }
    cp_discard_has_data: coverpoint fifo_item.data_marker_out
      iff (control_item.rst_n === 1'b1 && non_active_discard_beat1) {
      bins no_data   = {1'b0};
      bins with_data = {1'b1};
    }
    cp_discard_credit: coverpoint demux_item.credit
      iff (control_item.rst_n === 1'b1 && non_active_discard_beat1) {
      bins no_credit_comp = {1'b0};
      bins release_credit = {1'b1};
    }
    cp_discard_pstop: coverpoint control_item.progress_stop
      iff (control_item.rst_n === 1'b1 && non_active_discard_beat1) {
      bins pstop_0 = {1'b0};
      bins pstop_1 = {1'b1};
    }
    cp_discard_silent: coverpoint {demux_item.sel, (demux_item.output_message == 64'h0)}
      iff (control_item.rst_n === 1'b1 && (non_active_discard_beat1 || tx_phase == PH_NON_ACTIVE_DISC_B2)) {
      bins silent = {{2'b00, 1'b1}};
    }
    cx_discard_class_x_data: cross cp_discard_class, cp_discard_has_data;
  endgroup

  // ===========================================================================
  // 7. Progress Stop coverage (Decoder_SBTX_progress_stop_vseq)
  // ===========================================================================
  covergroup cg_progress_stop;
    option.per_instance = 1;

    cp_idle_pstop_gate: coverpoint {control_item.progress_stop, fifo_item.rd_en}
      iff (control_item.rst_n === 1'b1 && cur_tx_kind == TX_IDLE && control_item.state === ACTIVE && !fifo_item.empty_flag) {
      bins stalled_pstop1 = {2'b10};
      bins popped_pstop0  = {2'b01};
    }
    cp_mid_tx_pstop: coverpoint cur_tx_kind
      iff (control_item.rst_n === 1'b1 && control_item.state === ACTIVE && control_item.progress_stop === 1'b1) {
      bins in_idle          = {TX_IDLE};
      bins mid_d2d          = {TX_D2D};
      bins mid_local_rar_rd = {TX_LOCAL_RAR_RD};
      bins mid_local_rar_wr = {TX_LOCAL_RAR_WR};
    }
    cp_non_active_override: coverpoint control_item.state
      iff (control_item.rst_n === 1'b1 && cur_tx_kind == TX_IDLE && !fifo_item.empty_flag && control_item.progress_stop === 1'b1 && fifo_item.rd_en === 1'b1) {
      bins phyretrain = {PHYRETRAIN};
      bins trainerror = {TRAINERROR};
    }
    cp_pstop_edges: coverpoint control_item.progress_stop
      iff (control_item.rst_n === 1'b1 && control_item.state === ACTIVE) {
      bins rise = (1'b0 => 1'b1);
      bins fall = (1'b1 => 1'b0);
    }
  endgroup

  // ===========================================================================
  // 8. Mid Reset coverage (Decoder_SBTX_mid_reset_vseq)
  // ===========================================================================
  covergroup cg_mid_reset;
    option.per_instance = 1;

    cp_reset_from_tx: coverpoint cur_tx_kind
      iff (prev_rst_n === 1'b1 && control_item.rst_n === 1'b0) {
      bins from_d2d                = {TX_D2D};
      bins from_local_rar_rd       = {TX_LOCAL_RAR_RD};
      bins from_local_rar_wr       = {TX_LOCAL_RAR_WR};
      bins from_non_active_ur      = {TX_NON_ACTIVE_UR};
      bins from_non_active_discard = {TX_NON_ACTIVE_DISCARD};
    }
    cp_reset_pulse_len: coverpoint rst_pulse_cnt
      iff (prev_rst_n === 1'b0 && control_item.rst_n === 1'b1) {
      bins pulse_1      = {1};
      bins pulse_2      = {2};
      bins pulse_3_plus = {[3:$]};
    }
    cp_release_empty: coverpoint fifo_item.empty_flag
      iff (prev_rst_n === 1'b0 && control_item.rst_n === 1'b1) {
      bins release_non_empty = {1'b0};
      bins release_empty     = {1'b1};
    }
  endgroup

  // ===========================================================================
  // 9. PE Backpressure Retry coverage (Decoder_SBTX_pe_backpressure_retry_vseq)
  // ===========================================================================
  covergroup cg_pe_backpressure_retry;
    option.per_instance = 1;

    cp_pe_resend_req: coverpoint pe_item.d2d_resend_req
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_PE_WAIT) {
      bins grant = {1'b0};
      bins retry = {1'b1};
    }
    cp_pe_hold_len: coverpoint pe_hold_cnt
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_PE_WAIT && pe_item.d2d_resend_req === 1'b0) {
      bins hold_0   = {0};
      bins hold_1   = {1};
      bins hold_2   = {2};
      bins hold_3_6 = {[3:6]};
    }
    cp_pe_grant_next: coverpoint {pe_item.data_marker, fifo_item.rd_en}
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_PE_WAIT && pe_item.d2d_resend_req === 1'b0) {
      bins to_idle_no_pop  = {2'b00};
      bins to_d2d_data_pop = {2'b11};
    }
    cx_hold_x_next: cross cp_pe_hold_len, cp_pe_grant_next;
  endgroup

  // ===========================================================================
  // 10. UIRB Variable Latency coverage (Decoder_SBTX_uirb_variable_latency_vseq)
  // ===========================================================================
  covergroup cg_uirb_variable_latency;
    option.per_instance = 1;

    cp_uirb_latency: coverpoint uirb_wait_cnt
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_UIRB_WAIT && !uirb_done_seen && uirb_item.uirb_done === 1'b1) {
      bins lat_1 = {1};
      bins lat_2 = {2};
      bins lat_3 = {3};
      bins lat_4 = {4};
      bins lat_5 = {5};
    }
    cp_uirb_op_type: coverpoint uirb_is_wr
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_UIRB_WAIT && !uirb_done_seen && uirb_item.uirb_done === 1'b1) {
      bins local_rd = {1'b0};
      bins local_wr = {1'b1};
    }
    cp_resp_while_not_done: coverpoint (uirb_item.uirb_resp != 64'h0)
      iff (control_item.rst_n === 1'b1 && tx_phase == PH_UIRB_WAIT && !uirb_done_seen && uirb_item.uirb_done === 1'b0) {
      bins zero_resp       = {1'b0};
      bins nonzero_ignored = {1'b1};
    }
    cx_lat_x_op: cross cp_uirb_latency, cp_uirb_op_type;
  endgroup

  // ===========================================================================
  // 11. All LTSM States coverage (Decoder_SBTX_all_ltsm_states_vseq)
  // ===========================================================================
  covergroup cg_all_ltsm_states;
    option.per_instance = 1;

    cp_ltsm_state: coverpoint control_item.state
      iff (control_item.rst_n === 1'b1 && cur_tx_kind == TX_IDLE && fifo_item.rd_en === 1'b1) {
      bins st_reset      = {RESET};
      bins st_sbinit     = {SBINIT};
      bins st_mbinit     = {MBINIT};
      bins st_mbtrain    = {MBTRAIN};
      bins st_linkinit   = {LINKINIT};
      bins st_active     = {ACTIVE};
      bins st_phyretrain = {PHYRETRAIN};
      bins st_trainerror = {TRAINERROR};
    }
    cp_active_transitions: coverpoint (control_item.state === ACTIVE) iff (control_item.rst_n === 1'b1) {
      bins enter_active = (1'b0 => 1'b1);
      bins exit_active  = (1'b1 => 1'b0);
    }
    cp_state_for_bundle: coverpoint control_item.state
      iff (control_item.rst_n === 1'b1 && (d2d_hdr_beat || local_rar_rd_hdr_beat || local_rar_wr_hdr_beat || non_active_ur_beat1 || non_active_discard_beat1)) {
      bins all_states[] = {RESET, SBINIT, MBINIT, MBTRAIN, LINKINIT, ACTIVE, PHYRETRAIN, TRAINERROR};
    }
    cp_bundle_pkt_kind: coverpoint bundle_pkt_kind
      iff (control_item.rst_n === 1'b1 && (d2d_hdr_beat || local_rar_rd_hdr_beat || local_rar_wr_hdr_beat || non_active_ur_beat1 || non_active_discard_beat1)) {
      bins local_rar_rd = {0};
      bins local_rar_wr = {1};
      bins remote_rar   = {2};
      bins sb_comp      = {3};
    }
    cx_state_x_bundle: cross cp_state_for_bundle, cp_bundle_pkt_kind;
  endgroup

  // ===========================================================================
  // 12. Back-to-Back Streaming coverage (Decoder_SBTX_back_to_back_streaming_vseq)
  // ===========================================================================
  covergroup cg_back_to_back_streaming;
    option.per_instance = 1;

    cp_b2b_immediate_pop: coverpoint prev_tx_kind
      iff (control_item.rst_n === 1'b1 && cur_tx_kind == TX_IDLE && !fifo_item.empty_flag && fifo_item.rd_en === 1'b1 && prev_tx_kind != TX_IDLE) {
      bins from_d2d                = {TX_D2D};
      bins from_local_rar_rd       = {TX_LOCAL_RAR_RD};
      bins from_local_rar_wr       = {TX_LOCAL_RAR_WR};
      bins from_non_active_ur      = {TX_NON_ACTIVE_UR};
      bins from_non_active_discard = {TX_NON_ACTIVE_DISCARD};
    }
    cp_b2b_mode: coverpoint (control_item.state === ACTIVE)
      iff (control_item.rst_n === 1'b1 && cur_tx_kind == TX_IDLE && !fifo_item.empty_flag && fifo_item.rd_en === 1'b1 && prev_tx_kind != TX_IDLE) {
      bins active_b2b     = {1'b1};
      bins non_active_b2b = {1'b0};
    }
    cp_tx_all_kinds: coverpoint cur_tx_kind iff (control_item.rst_n === 1'b1) {
      bins all_kinds[] = {TX_IDLE, TX_D2D, TX_LOCAL_RAR_RD, TX_LOCAL_RAR_WR,
                          TX_NON_ACTIVE_UR, TX_NON_ACTIVE_DISCARD};
    }
  endgroup

  // ===========================================================================
  // Constructor & Build Phase
  // ===========================================================================
  function new(string name = "Decoder_SBTX_coverage", uvm_component parent = null);
    super.new(name, parent);
    cg_sanity                    = new();
    cg_local_rar_read            = new();
    cg_local_rar_write           = new();
    cg_active_d2d_forward        = new();
    cg_non_active_remote_rar_ur  = new();
    cg_non_active_discard        = new();
    cg_progress_stop             = new();
    cg_mid_reset                 = new();
    cg_pe_backpressure_retry     = new();
    cg_uirb_variable_latency     = new();
    cg_all_ltsm_states           = new();
    cg_back_to_back_streaming    = new();
    reset_shadow_state();
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    control_imp  = new("control_imp", this);
    top_ctrl_imp = new("top_ctrl_imp", this);
    fifo_imp     = new("fifo_imp", this);
    fifo_src_imp = new("fifo_src_imp", this);
    uirb_imp     = new("uirb_imp", this);
    pe_imp       = new("pe_imp", this);
    pe_d2d_imp   = new("pe_d2d_imp", this);
    demux_imp    = new("demux_imp", this);
    control_item = Decoder_SBTX_control_sequence_item::type_id::create("control_item");
    fifo_item    = Decoder_SBTX_fifo_sequence_item::type_id::create("fifo_item");
    uirb_item    = Decoder_SBTX_uirb_sequence_item::type_id::create("uirb_item");
    pe_item      = Decoder_SBTX_pe_sequence_item::type_id::create("pe_item");
    demux_item   = Decoder_SBTX_demux_sequence_item::type_id::create("demux_item");
    first_cycle_skipped = 1'b0;
  endfunction

  virtual function void reset_shadow_state();
    tx_phase              = PH_IDLE;
    tx_kind               = TX_IDLE;
    cur_tx_kind           = TX_IDLE;
    prev_tx_kind          = TX_IDLE;
    pe_has_data           = 1'b0;
    uirb_is_wr            = 1'b0;
    uirb_done_seen        = 1'b0;
    just_finished_wr_cmpl = 1'b0;
    prev_rst_n            = 1'b0;
    rst_pulse_cnt         = 0;
    pe_hold_cnt           = 0;
    uirb_wait_cnt         = 0;
  endfunction

  // ===========================================================================
  // Monitor Write Callbacks & Cycle-Aligned Sampling
  // ===========================================================================
  virtual function void write_control(Decoder_SBTX_control_sequence_item t);
    control_item  = t;
    control_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  virtual function void write_top_ctrl(sbtx_top_ctrl_sequence_item t);
    control_item.rst_n         = t.RST_n;
    control_item.state         = t.State;
    control_item.progress_stop = t.Progress_Stop;
    control_valid              = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  virtual function void write_fifo(Decoder_SBTX_fifo_sequence_item t);
    fifo_item  = t;
    fifo_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  virtual function void write_fifo_src(FIFO_SBTX_sequence_item t);
    fifo_src_item  = t;
    fifo_src_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  virtual function void write_uirb(Decoder_SBTX_uirb_sequence_item t);
    uirb_item  = t;
    uirb_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  virtual function void write_pe(Decoder_SBTX_pe_sequence_item t);
    pe_item  = t;
    pe_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  virtual function void write_pe_d2d(pe_sbtx_D2D_sequence_item t);
    pe_d2d_item  = t;
    pe_d2d_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  virtual function void write_demux(Decoder_SBTX_demux_sequence_item t);
    demux_item  = t;
    demux_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  // True once every connected monitor has written its item for the current cycle
  virtual function bit all_valid();
    return control_valid && fifo_valid && fifo_src_valid && uirb_valid && pe_valid && pe_d2d_valid && demux_valid;
  endfunction

  // Computes external-port beat qualifiers and samples all covergroups
  virtual function void sample_and_advance();
    control_valid  = 1'b0;
    fifo_valid     = 1'b0;
    fifo_src_valid = 1'b0;
    uirb_valid     = 1'b0;
    pe_valid       = 1'b0;
    pe_d2d_valid   = 1'b0;
    demux_valid    = 1'b0;

    // Skip the first uninitialized cycle (matches Decoder_SBTX_scoreboard)
    if (!first_cycle_skipped) begin
      first_cycle_skipped = 1'b1;
      return;
    end

    // Overlay FIFO-driven signals from FIFO_SBTX monitor
    fifo_item.empty_flag              = fifo_src_item.empty;
    fifo_item.interface_message       = fifo_src_item.data_out;
    fifo_item.data_marker_out         = fifo_src_item.data_marker_out;
    fifo_item.reg_acc_marker_out      = fifo_src_item.reg_acc_marker_out;
    fifo_item.reg_acc_data_marker_out = fifo_src_item.reg_acc_data_marker_out;
    fifo_item.comp_marker_out         = fifo_src_item.comp_marker_out;
    fifo_item.rd_ack                  = fifo_src_item.rd_ack;
    pe_item.d2d_resend_req            = pe_d2d_item.resend_req;

    // 1. Decode external port signals
    rx_hdr   = sb_rar_hdr_s'(fifo_item.interface_message);
    cmpl_out = sb_cmpl_hdr_s'(demux_item.output_message);

    // Clear all beat qualifiers
    d2d_hdr_beat             = 1'b0;
    local_rar_rd_hdr_beat    = 1'b0;
    local_rar_rd_cmpl_hdr    = 1'b0;
    local_rar_wr_hdr_beat    = 1'b0;
    local_rar_wr_cmpl_hdr    = 1'b0;
    non_active_ur_beat1      = 1'b0;
    non_active_discard_beat1 = 1'b0;
    cur_tx_kind              = tx_kind;

    // Classify current cycle strictly from external port activity + black-box phase
    case (tx_phase)
      PH_ACTIVE_HDR: begin
        if (uirb_item.uirb_rd_en === 1'b1) begin
          cur_tx_kind           = TX_LOCAL_RAR_RD;
          local_rar_rd_hdr_beat = 1'b1;
        end
        else if (fifo_item.reg_acc_marker_out && fifo_item.data_marker_out &&
                 (rx_hdr.dstid[2] != Remote_Terminated_Request) && fifo_item.rd_en === 1'b1) begin
          cur_tx_kind           = TX_LOCAL_RAR_WR;
          local_rar_wr_hdr_beat = 1'b1;
        end
        else if (pe_item.d2d_en === 1'b1 && demux_item.sel === 2'b01) begin
          cur_tx_kind  = TX_D2D;
          d2d_hdr_beat = 1'b1;
        end
      end

      PH_NON_ACTIVE_B1: begin
        if (demux_item.sel === 2'b10 && demux_item.credit === 1'b1) begin
          cur_tx_kind         = TX_NON_ACTIVE_UR;
          non_active_ur_beat1 = 1'b1;
        end
        else begin
          cur_tx_kind              = TX_NON_ACTIVE_DISCARD;
          non_active_discard_beat1 = 1'b1;
        end
      end

      PH_NON_ACTIVE_UR_B2: begin
        cur_tx_kind = TX_NON_ACTIVE_UR;
      end

      PH_NON_ACTIVE_DISC_B2: begin
        cur_tx_kind = TX_NON_ACTIVE_DISCARD;
      end

      PH_PE_WAIT: begin
        cur_tx_kind = TX_D2D;
      end

      PH_D2D_DATA: begin
        cur_tx_kind = TX_D2D;
      end

      PH_LOCAL_WR_DATA: begin
        cur_tx_kind = TX_LOCAL_RAR_WR;
      end

      PH_UIRB_WAIT: begin
        cur_tx_kind = uirb_is_wr ? TX_LOCAL_RAR_WR : TX_LOCAL_RAR_RD;
        if (uirb_done_seen && demux_item.sel === 2'b10) begin
          if (uirb_is_wr)
            local_rar_wr_cmpl_hdr = 1'b1;
          else
            local_rar_rd_cmpl_hdr = 1'b1;
        end
      end

      PH_UIRB_RD_DATA: begin
        cur_tx_kind = TX_LOCAL_RAR_RD;
      end

      default: begin
        cur_tx_kind = TX_IDLE;
      end
    endcase

    // D2D forwarding packet class
    if (fifo_item.reg_acc_marker_out && (rx_hdr.dstid[2] == Remote_Terminated_Request) && !fifo_item.comp_marker_out)
      d2d_pkt_cls = 0; // Remote RAR
    else if (!fifo_item.reg_acc_marker_out && !fifo_item.comp_marker_out)
      d2d_pkt_cls = 1; // SB Msg
    else if (!fifo_item.reg_acc_marker_out && fifo_item.comp_marker_out)
      d2d_pkt_cls = 2; // Completion
    else
      d2d_pkt_cls = 3; // Other

    // Non-ACTIVE discard packet class
    if (fifo_item.reg_acc_marker_out && (rx_hdr.dstid[2] != Remote_Terminated_Request) && !fifo_item.comp_marker_out)
      discard_pkt_cls = 0; // Local RAR
    else if (!fifo_item.reg_acc_marker_out && !fifo_item.comp_marker_out)
      discard_pkt_cls = 1; // SB Msg
    else if (!fifo_item.reg_acc_marker_out && fifo_item.comp_marker_out)
      discard_pkt_cls = 2; // Completion
    else
      discard_pkt_cls = 3; // Other

    // All-LTSM-states 4-packet bundle kind
    if (fifo_item.reg_acc_marker_out && !fifo_item.data_marker_out && (rx_hdr.dstid[2] != Remote_Terminated_Request))
      bundle_pkt_kind = 0; // Local RAR Rd
    else if (fifo_item.reg_acc_marker_out && fifo_item.data_marker_out && (rx_hdr.dstid[2] != Remote_Terminated_Request))
      bundle_pkt_kind = 1; // Local RAR Wr
    else if (fifo_item.reg_acc_marker_out && (rx_hdr.dstid[2] == Remote_Terminated_Request))
      bundle_pkt_kind = 2; // Remote RAR
    else if (!fifo_item.reg_acc_marker_out && fifo_item.comp_marker_out)
      bundle_pkt_kind = 3; // SB Comp
    else
      bundle_pkt_kind = 4; // Other

    // Sanity flow kind (observable external port signatures)
    if (d2d_hdr_beat && !pe_item.data_marker && !pe_item.comp_marker)
      sanity_flow_kind = 0; // 1-word Remote D2D
    else if (local_rar_rd_cmpl_hdr && cmpl_out.opcode === SB_CMPL_WITH_32B_DATA && cmpl_out.status === SC)
      sanity_flow_kind = 1; // 32b Local RAR Rd completion
    else if (local_rar_wr_cmpl_hdr && cmpl_out.opcode === SB_CMPL_NO_DATA && cmpl_out.status === SC)
      sanity_flow_kind = 2; // Local RAR Wr completion
    else
      sanity_flow_kind = 3; // Other

    // 2. Sample all 12 scenario covergroups
    cg_sanity.sample();
    cg_local_rar_read.sample();
    cg_local_rar_write.sample();
    cg_active_d2d_forward.sample();
    cg_non_active_remote_rar_ur.sample();
    cg_non_active_discard.sample();
    cg_progress_stop.sample();
    cg_mid_reset.sample();
    cg_pe_backpressure_retry.sample();
    cg_uirb_variable_latency.sample();
    cg_all_ltsm_states.sample();
    cg_back_to_back_streaming.sample();

    // 3. Advance black-box protocol tracking for the next cycle
    update_state();
  endfunction

  // Advances black-box protocol state strictly from external interface handshakes
  virtual function void update_state();
    if (control_item.rst_n === 1'b0) begin
      rst_pulse_cnt         = rst_pulse_cnt + 1;
      tx_phase              = PH_IDLE;
      tx_kind               = TX_IDLE;
      prev_tx_kind          = TX_IDLE;
      pe_has_data           = 1'b0;
      uirb_is_wr            = 1'b0;
      uirb_done_seen        = 1'b0;
      just_finished_wr_cmpl = 1'b0;
      pe_hold_cnt           = 0;
      uirb_wait_cnt         = 0;
      prev_rst_n            = 1'b0;
      return;
    end

    if (prev_rst_n === 1'b0) begin
      rst_pulse_cnt = 0;
    end

    just_finished_wr_cmpl = local_rar_wr_cmpl_hdr;
    prev_tx_kind          = cur_tx_kind;

    case (tx_phase)
      PH_IDLE: begin
        tx_kind = TX_IDLE;
        if (fifo_item.rd_en === 1'b1) begin
          tx_phase = (control_item.state === ACTIVE) ? PH_ACTIVE_HDR : PH_NON_ACTIVE_B1;
        end
      end

      PH_ACTIVE_HDR: begin
        if (uirb_item.uirb_rd_en === 1'b1) begin
          tx_kind        = TX_LOCAL_RAR_RD;
          tx_phase       = PH_UIRB_WAIT;
          uirb_is_wr     = 1'b0;
          uirb_done_seen = 1'b0;
          uirb_wait_cnt  = 1;
        end
        else if (fifo_item.reg_acc_marker_out && fifo_item.data_marker_out &&
                 (rx_hdr.dstid[2] != Remote_Terminated_Request) && fifo_item.rd_en === 1'b1) begin
          tx_kind  = TX_LOCAL_RAR_WR;
          tx_phase = PH_LOCAL_WR_DATA;
        end
        else if (pe_item.d2d_en === 1'b1 && demux_item.sel === 2'b01) begin
          tx_kind     = TX_D2D;
          tx_phase    = PH_PE_WAIT;
          pe_has_data = pe_item.data_marker;
          pe_hold_cnt = 0;
        end
        else begin
          tx_kind  = TX_IDLE;
          tx_phase = PH_IDLE;
        end
      end

      PH_NON_ACTIVE_B1: begin
        if (demux_item.sel === 2'b10 && demux_item.credit === 1'b1) begin
          tx_kind  = TX_NON_ACTIVE_UR;
          tx_phase = PH_NON_ACTIVE_UR_B2;
        end
        else begin
          tx_kind  = TX_NON_ACTIVE_DISCARD;
          tx_phase = PH_NON_ACTIVE_DISC_B2;
        end
      end

      PH_NON_ACTIVE_UR_B2,
      PH_NON_ACTIVE_DISC_B2,
      PH_D2D_DATA,
      PH_UIRB_RD_DATA: begin
        tx_kind  = TX_IDLE;
        tx_phase = PH_IDLE;
      end

      PH_PE_WAIT: begin
        if (pe_item.d2d_resend_req === 1'b1) begin
          pe_hold_cnt = pe_hold_cnt + 1;
          tx_phase    = PH_PE_WAIT;
        end
        else if (pe_has_data) begin
          pe_hold_cnt = 0;
          tx_phase    = PH_D2D_DATA;
        end
        else begin
          pe_hold_cnt = 0;
          tx_kind     = TX_IDLE;
          tx_phase    = PH_IDLE;
        end
      end

      PH_LOCAL_WR_DATA: begin
        tx_phase       = PH_UIRB_WAIT;
        uirb_is_wr     = 1'b1;
        uirb_done_seen = 1'b0;
        uirb_wait_cnt  = 1;
      end

      PH_UIRB_WAIT: begin
        if (!uirb_done_seen) begin
          if (uirb_item.uirb_done === 1'b1) begin
            uirb_done_seen = 1'b1;
          end
          else begin
            uirb_wait_cnt = uirb_wait_cnt + 1;
          end
        end
        else if (demux_item.sel === 2'b10) begin
          uirb_done_seen = 1'b0;
          uirb_wait_cnt  = 0;
          if (uirb_is_wr) begin
            tx_kind  = TX_IDLE;
            tx_phase = PH_IDLE;
          end
          else begin
            tx_phase = PH_UIRB_RD_DATA;
          end
        end
      end

      default: begin
        tx_kind  = TX_IDLE;
        tx_phase = PH_IDLE;
      end
    endcase

    prev_rst_n = 1'b1;
  endfunction
endclass

`endif // DECODER_SBTX_COVERAGE_SVH
