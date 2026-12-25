`ifndef SBTX_TOP_SCOREBOARD_SVH
`define SBTX_TOP_SCOREBOARD_SVH

class sbtx_top_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(sbtx_top_scoreboard)

  // =========================================================================
  // 1. CONSTANTS & INTERNAL TYPES
  // =========================================================================
  localparam logic [DATA_WIDTH-1:0] SBINIT_PATTERN_WORD = 64'h5555_5555_5555_5555;

  // (Layer 2+) Atomic 1-word (64b) or 2-word (128b) packet wrapper
  typedef struct {
    logic [DATA_WIDTH-1:0] words[$];  // used to hold 1 or 2 words of SBTX_DATA (64b or 128b)
    realtime               emit_time; // time of arrival at scoreboard (for debug)
    string                 src_tag;   // source of packet ("PHY", "D2D_REQ", "D2D_RAR")
  } sb_pkt_t;

  // =========================================================================
  // 2. TLM ANALYSIS EXPORTS & FIFOS
  // =========================================================================
  // --- Input / Stimulus Ports (5) ---
  uvm_analysis_export   #(sbtx_top_ctrl_sequence_item)        sb_ctrl_seqr_aexport;        // LCLK: RST_n, State, Send_Pattern, Progress_Stop
  uvm_analysis_export   #(sbtx_top_sbrx_sbinit_sequence_item) sb_sbrx_sbinit_seqr_aexport; // SBCLK: SB_RST_n, Pattern_Detected
  uvm_analysis_export   #(pe_sbtx_PHY_sequence_item)          sb_pe_phy_seqr_aexport;      // LCLK: PHY msgs
  uvm_analysis_export   #(wr_control_sbtx_sequence_item)      sb_wr_control_pkt_aexport;   // LCLK: Assembled D2D pkts
  uvm_analysis_export   #(Decoder_SBTX_uirb_sequence_item)    sb_dec_uirb_seqr_aexport;    // LCLK: Reactive UIRB_Done + UIRB_Resp

  // --- Output / Monitor Ports (4) ---
  uvm_analysis_export   #(sbtx_top_ctrl_sequence_item)        sb_ctrl_aexport;             // LCLK: pl_cfg_crd, UIE, Pattern_Done_Synch, Ser_Done, Comp_*
  uvm_analysis_export   #(sbtx_top_sbrx_sbinit_sequence_item) sb_sbrx_sbinit_aexport;      // SBCLK: Pattern_Done
  uvm_analysis_export   #(sbtx_top_sb_serial_sequence_item)   sb_sb_serial_aexport;        // SBCLK: Deserialized 64b SBTX_DATA
  uvm_analysis_export   #(Decoder_SBTX_uirb_sequence_item)    sb_dec_uirb_aexport;         // LCLK: UIRB_RD_EN, UIRB_WR_EN, Addr, BE

  // --- Input FIFOs (5) ---
  uvm_tlm_analysis_fifo #(sbtx_top_ctrl_sequence_item)        sb_ctrl_seqr_fifo;
  uvm_tlm_analysis_fifo #(sbtx_top_sbrx_sbinit_sequence_item) sb_sbrx_sbinit_seqr_fifo;
  uvm_tlm_analysis_fifo #(pe_sbtx_PHY_sequence_item)          sb_pe_phy_seqr_fifo;
  uvm_tlm_analysis_fifo #(wr_control_sbtx_sequence_item)      sb_wr_control_pkt_fifo;
  uvm_tlm_analysis_fifo #(Decoder_SBTX_uirb_sequence_item)    sb_dec_uirb_seqr_fifo;

  // --- Output FIFOs (4) ---
  uvm_tlm_analysis_fifo #(sbtx_top_ctrl_sequence_item)        sb_ctrl_fifo;
  uvm_tlm_analysis_fifo #(sbtx_top_sbrx_sbinit_sequence_item) sb_sbrx_sbinit_fifo;
  uvm_tlm_analysis_fifo #(sbtx_top_sb_serial_sequence_item)   sb_sb_serial_fifo;
  uvm_tlm_analysis_fifo #(Decoder_SBTX_uirb_sequence_item)    sb_dec_uirb_fifo;

  // =========================================================================
  // 3. SHADOW DUT STATE VARIABLES
  // =========================================================================
  // Control state (LCLK)
  LTSM_state cur_state;
  bit        cur_send_pattern;
  bit        cur_progress_stop;

  // SBINIT bring-up state 
  bit        pat_detected_seen;
  bit        pat_done_seen;
  int        pat_words_after_det;
  int        out_of_rst_words_seen;

  // =========================================================================
  // 4. EXPECTED & ACTUAL QUEUES, COUNTERS & STATS
  // =========================================================================
  // --- SBCLK Serial Bus Queues (Layer 2: Multi-Head OOO) ---
  sb_pkt_t               exp_phy_q[$];
  sb_pkt_t               exp_d2d_req_q[$];
  sb_pkt_t               exp_d2d_rar_q[$];
  logic [DATA_WIDTH-1:0] act_sb_q[$];       // Used to hold 1 or 2 words of SBTX_DATA (64b or 128b) from sb_serial_mon_loop()

  // --- LCLK Completion & UIRB Queues (Layer 2 / Layer 3) ---
  logic [DATA_WIDTH-1:0] exp_comp_q[$];
  logic [DATA_WIDTH-1:0] act_comp_q[$];
  // (Layer 3) exp_uirb_req_q, act_uirb_req_q, pending_rar_q

  // --- Per-Signal Status Counters (Layer 1 / Layer 2 / Layer 4) ---
  int exp_pat_done_cnt,  act_pat_done_cnt;   // Layer 1 (SBCLK)
  int exp_pat_synch_cnt, act_pat_synch_cnt;  // Layer 1 (LCLK)
  int exp_rdi_crd_cnt,   act_rdi_crd_cnt;    // Layer 2 (LCLK)
  int exp_uie_cnt,       act_uie_cnt;        // Layer 2 (LCLK)

  // --- Synchronization & Statistics ---
  event drain_ev;
  int   pass_count;
  int   error_count;

  // =========================================================================
  // 5. UVM LIFECYCLE PHASES
  // =========================================================================
  // - new()
  // - build_phase()   : construct all 9 exports + 9 FIFOs + zero state/stats
  // - connect_phase() : bind each *_aexport -> *_fifo.analysis_export
  // - run_phase()     : fork ... join_none for active input & output loops
  // - check_phase()   : audit all queues empty & all counters equal
  // - report_phase()  : print summary table (pass/error + per-path counts)

  // =========================================================================
  // 6. INPUT / PREDICTOR LOOPS (Stimulus -> State & exp_* Queues)
  // =========================================================================
  // - ctrl_seqr_loop()        [Layer 1] RST_n flush, State, Send_Pattern, Progress_Stop
  // - sbrx_seqr_loop()        [Layer 1] Pattern_Detected -> arm Pattern_Done/Synch
  // - phy_input_loop()        [Layer 2] pe_phy_seqr_fifo -> exp_phy_q
  // - d2d_input_loop()        [Layer 2] wr_control_pkt_fifo -> exp_d2d_* / exp_comp_q / exp_rdi_crd / exp_uie
  // - uirb_seqr_loop()        [Layer 3] UIRB_Done + UIRB_Resp -> exp_comp_q + exp_rdi_crd

  // =========================================================================
  // 7. OUTPUT / MONITOR LOOPS (DUT Pins -> act_* Queues & Counters)
  // =========================================================================
  // - ctrl_mon_loop()         [Layer 1+] Pattern_Done_Synch, pl_cfg_crd, UIE, Comp_Vld/Msg, Ser_Done
  // - sbrx_mon_loop()         [Layer 1]  Pattern_Done (SBCLK)
  // - sb_serial_mon_loop()    [Layer 1+] SBINIT phase checks -> Layer 2 act_sb_q
  // - uirb_mon_loop()         [Layer 3]  UIRB_RD_EN / UIRB_WR_EN / Addr / BE

  // =========================================================================
  // 8. MATCHERS / COMPARATORS (Dual-Queue & Multi-Head OOO)
  // =========================================================================
  // - try_match_sb()          [Layer 2] Multi-head OOO check across exp_phy/d2d_req/d2d_rar
  // - try_match_comp()        [Layer 2] In-order dual-queue check for exp_comp_q vs act_comp_q
  // - try_match_uirb()        [Layer 3] In-order dual-queue check for exp_uirb_req_q vs act_uirb_req_q

  // =========================================================================
  // 9. HELPER, RESET & DRAIN UTILITIES
  // =========================================================================
  // - flush_on_reset()        [Layer 1] Clear all queues, counters, and shadow state on !RST_n
  // - is_drained()            [Layer 1+] True when all queues empty & counters match
  // - wait_for_drain()        [Layer 1+] Called by base_test before drop_objection()
  // - check_queue_empty()     [Layer 1+] Reusable check_phase() helper to avoid repetition
  // - format_ur_comp()        [Layer 2]  Replicates Decoder_SBTX Format_Comp() for UR headers

endclass

`endif // SBTX_TOP_SCOREBOARD_SVH