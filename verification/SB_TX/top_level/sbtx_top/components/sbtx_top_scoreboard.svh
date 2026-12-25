`ifndef SBTX_TOP_SCOREBOARD_SVH
`define SBTX_TOP_SCOREBOARD_SVH

// =============================================================================
// sbtx_top_scoreboard.svh — SHARED CONTRACT (Frozen Header for Track A & B)
// =============================================================================
// To work in parallel with zero Git merge conflicts:
//   - Keep shared types, FIFOs, state, queues, and extern prototypes here.
//   - Track A (SBCLK Serial, Bring-up, Lifecycle) edits:
//       components/sbtx_top_sb_serial_impl.svh
//   - Track B (LCLK D2D Decode, UIRB, Completions, Ctrl Mon) edits:
//       components/sbtx_top_sb_lclk_impl.svh
// =============================================================================

class sbtx_top_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(sbtx_top_scoreboard)

  // =========================================================================
  // 1. CONSTANTS & INTERNAL TYPES
  // =========================================================================
  localparam logic [DATA_WIDTH-1:0] SBINIT_PATTERN_WORD    = 64'h5555_5555_5555_5555;
  localparam logic [DATA_WIDTH-1:0] SBINIT_OUT_OF_RST_WORD = 64'h0600_0100_0024_4012;

  typedef enum logic [1:0] {
    PHY_PKT       = 2'b00,
    D2D_COMPL_PKT = 2'b01,
    D2D_REQ_PKT   = 2'b10,
    D2D_RAR_PKT   = 2'b11
  } packet_type_e;

  // Atomic 1-word (64b) or 2-word (128b) packet wrapper for SBTX_DATA
  typedef struct {
    logic [DATA_WIDTH-1:0] header;  
    logic [DATA_WIDTH-1:0] data;
    bit                    has_data;  
    realtime               emit_time; // arrival time at scoreboard (for debug)
    packet_type_e          src_tag;   // PHY_PKT / D2D_COMPL_PKT / D2D_REQ_PKT / D2D_RAR_PKT
  } sb_pkt_t;

  // Local UIRB register-access transaction (Track B)
  typedef struct {
    bit                    is_wr;
    bit                    is_rd;
    logic [23:0]           addr;
    logic [7:0]            be;
    logic [DATA_WIDTH-1:0] data;      // write payload (0 for reads)
    logic [DATA_WIDTH-1:0] orig_hdr;  // original 64b RAR header (needed to build completion header)
    realtime               emit_time;
  } uirb_req_t;

  // =========================================================================
  // 2. TLM ANALYSIS EXPORTS & FIFOS (10 Total: 5 Input + 5 Output)
  // =========================================================================
  // --- Input / Stimulus Ports (5) ---
  uvm_analysis_export   #(sbtx_top_ctrl_sequence_item)        sb_ctrl_seqr_aexport;        // LCLK: RST_n, State, Send_Pattern, Progress_Stop
  uvm_analysis_export   #(sbtx_top_sbrx_sbinit_sequence_item) sb_sbrx_sbinit_seqr_aexport; // SBCLK: SB_RST_n, Pattern_Detected
  uvm_analysis_export   #(pe_sbtx_PHY_sequence_item)          sb_pe_phy_seqr_aexport;      // LCLK: PHY msgs
  uvm_analysis_export   #(wr_control_sbtx_sequence_item)      sb_wr_control_pkt_aexport;   // LCLK: Assembled D2D pkts
  uvm_analysis_export   #(Decoder_SBTX_uirb_sequence_item)    sb_dec_uirb_seqr_aexport;    // LCLK: Reactive UIRB_Done + UIRB_Resp

  // --- Output / Monitor Ports (5) ---
  uvm_analysis_export   #(sbtx_top_ctrl_sequence_item)        sb_ctrl_mon_aexport;         // LCLK: pl_cfg_crd, UIE, Pattern_Done_Synch, Ser_Done, PHY_Resend_Req
  uvm_analysis_export   #(sbtx_top_sbrx_sbinit_sequence_item) sb_sbrx_mon_aexport;         // SBCLK: Pattern_Done
  uvm_analysis_export   #(sbtx_top_sbrx_comp_sequence_item)   sb_sbrx_comp_mon_aexport;    // LCLK: Comp_Vld, Completion_Message
  uvm_analysis_export   #(sbtx_top_sb_serial_sequence_item)   sb_sb_serial_mon_aexport;    // SBCLK: Deserialized 64b SBTX_DATA
  uvm_analysis_export   #(Decoder_SBTX_uirb_sequence_item)    sb_uirb_mon_aexport;         // LCLK: UIRB_RD_EN, UIRB_WR_EN, Addr, BE, Data

  // --- Input FIFOs (5) ---
  uvm_tlm_analysis_fifo #(sbtx_top_ctrl_sequence_item)        sb_ctrl_seqr_fifo;
  uvm_tlm_analysis_fifo #(sbtx_top_sbrx_sbinit_sequence_item) sb_sbrx_sbinit_seqr_fifo;
  uvm_tlm_analysis_fifo #(pe_sbtx_PHY_sequence_item)          sb_pe_phy_seqr_fifo;
  uvm_tlm_analysis_fifo #(wr_control_sbtx_sequence_item)      sb_wr_control_pkt_fifo;
  uvm_tlm_analysis_fifo #(Decoder_SBTX_uirb_sequence_item)    sb_dec_uirb_seqr_fifo;

  // --- Output FIFOs (5) ---
  uvm_tlm_analysis_fifo #(sbtx_top_ctrl_sequence_item)        sb_ctrl_mon_fifo;
  uvm_tlm_analysis_fifo #(sbtx_top_sbrx_sbinit_sequence_item) sb_sbrx_mon_fifo;
  uvm_tlm_analysis_fifo #(sbtx_top_sbrx_comp_sequence_item)   sb_sbrx_comp_mon_fifo;
  uvm_tlm_analysis_fifo #(sbtx_top_sb_serial_sequence_item)   sb_sb_serial_mon_fifo;
  uvm_tlm_analysis_fifo #(Decoder_SBTX_uirb_sequence_item)    sb_uirb_mon_fifo;

  // =========================================================================
  // 3. SHADOW DUT STATE VARIABLES
  // =========================================================================
  // Control state (LCLK — maintained by Track A ctrl_seqr_loop, read by Track B)
  LTSM_state_e cur_state;
  bit          cur_send_pattern;
  bit          cur_progress_stop;
  bit          in_reset;           // maintained by ctrl_seqr_loop (sole RST_n driver)
  realtime     reset_enter_time;   // timestamp when cur_state entered RESET (guards in-flight serial frames)
  bit          allow_inflight_oor; // allows an in-flight SBINIT_OUT_OF_RST_WORD after leaving SBINIT

  // SBINIT bring-up state (Track A)
  bit          pat_detected_seen;
  bit          pat_done_seen;
  int          pat_words_after_det;
  int          out_of_rst_words_seen;

  // 128-bit atomic packet lock on SBTX_DATA (Track A Layer 4)
  bit           sb_128b_locked;
  packet_type_e sb_locked_src;

  // =========================================================================
  // 4. EXPECTED & ACTUAL QUEUES, COUNTERS & STATS
  // =========================================================================
  // --- SBCLK Serial Bus Queues (Track A owns matcher; Track B pushes Remote D2D) ---
  sb_pkt_t               exp_phy_q[$];
  sb_pkt_t               exp_d2d_req_q[$];
  sb_pkt_t               exp_d2d_rar_q[$];
  sb_pkt_t               exp_d2d_compl_q[$];
  logic [DATA_WIDTH-1:0] act_sb_q[$];

  // --- LCLK Completion Queues (Track B) ---
  logic [DATA_WIDTH-1:0] exp_comp_q[$];
  logic [DATA_WIDTH-1:0] act_comp_q[$];

  // --- LCLK UIRB Queues (Track B) ---
  uirb_req_t             exp_uirb_req_q[$];
  uirb_req_t             act_uirb_req_q[$];
  uirb_req_t             pending_rar_q[$];   // In-flight local RARs waiting for UIRB_Done

  // --- Per-Signal Status Counters ---
  int exp_pat_done_cnt,  act_pat_done_cnt;   // Track A (SBCLK: Pattern_Done)
  int exp_pat_done_synch_cnt, act_pat_done_synch_cnt;  // Track A exp / Track B act (LCLK: Pattern_Done_Synch)
  int exp_rdi_crd_cnt,   act_rdi_crd_cnt;    // Track B (LCLK: pl_cfg_crd)
  int exp_uie_cnt,       act_uie_cnt;        // Track B (LCLK: UIE)
  int ser_done_cnt;                          // Track B (LCLK: Ser_Done pulses observed)

  // --- Synchronization & Statistics ---
  event drain_ev;
  int   pass_count  = 0;
  int   error_count = 0;

  // =========================================================================
  // 5. UVM LIFECYCLE PHASES
  // =========================================================================
  function new(string name = "sbtx_top_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // --- Input / Stimulus Ports (5) ---
    sb_ctrl_seqr_aexport        = new("sb_ctrl_seqr_aexport", this);
    sb_sbrx_sbinit_seqr_aexport = new("sb_sbrx_sbinit_seqr_aexport", this);
    sb_pe_phy_seqr_aexport      = new("sb_pe_phy_seqr_aexport", this);
    sb_wr_control_pkt_aexport   = new("sb_wr_control_pkt_aexport", this);
    sb_dec_uirb_seqr_aexport    = new("sb_dec_uirb_seqr_aexport", this);

    // --- Output / Monitor Ports (5) ---
    sb_ctrl_mon_aexport         = new("sb_ctrl_mon_aexport", this);
    sb_sbrx_mon_aexport         = new("sb_sbrx_mon_aexport", this);
    sb_sbrx_comp_mon_aexport    = new("sb_sbrx_comp_mon_aexport", this);
    sb_sb_serial_mon_aexport    = new("sb_sb_serial_mon_aexport", this);
    sb_uirb_mon_aexport         = new("sb_uirb_mon_aexport", this);

    // --- Input FIFOs (5) ---
    sb_ctrl_seqr_fifo           = new("sb_ctrl_seqr_fifo", this);
    sb_sbrx_sbinit_seqr_fifo    = new("sb_sbrx_sbinit_seqr_fifo", this);
    sb_pe_phy_seqr_fifo         = new("sb_pe_phy_seqr_fifo", this);
    sb_wr_control_pkt_fifo      = new("sb_wr_control_pkt_fifo", this);
    sb_dec_uirb_seqr_fifo       = new("sb_dec_uirb_seqr_fifo", this);

    // --- Output FIFOs (5) ---
    sb_ctrl_mon_fifo            = new("sb_ctrl_mon_fifo", this);
    sb_sbrx_mon_fifo            = new("sb_sbrx_mon_fifo", this);
    sb_sbrx_comp_mon_fifo       = new("sb_sbrx_comp_mon_fifo", this);
    sb_sb_serial_mon_fifo       = new("sb_sb_serial_mon_fifo", this);
    sb_uirb_mon_fifo            = new("sb_uirb_mon_fifo", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // --- Input / Stimulus Ports (5) ---
    sb_ctrl_seqr_aexport.connect(sb_ctrl_seqr_fifo.analysis_export);
    sb_sbrx_sbinit_seqr_aexport.connect(sb_sbrx_sbinit_seqr_fifo.analysis_export);
    sb_pe_phy_seqr_aexport.connect(sb_pe_phy_seqr_fifo.analysis_export);
    sb_wr_control_pkt_aexport.connect(sb_wr_control_pkt_fifo.analysis_export);
    sb_dec_uirb_seqr_aexport.connect(sb_dec_uirb_seqr_fifo.analysis_export);

    // --- Output / Monitor Ports (5) ---
    sb_ctrl_mon_aexport.connect(sb_ctrl_mon_fifo.analysis_export);
    sb_sbrx_mon_aexport.connect(sb_sbrx_mon_fifo.analysis_export);
    sb_sbrx_comp_mon_aexport.connect(sb_sbrx_comp_mon_fifo.analysis_export);
    sb_sb_serial_mon_aexport.connect(sb_sb_serial_mon_fifo.analysis_export);
    sb_uirb_mon_aexport.connect(sb_uirb_mon_fifo.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);

    fork
      // --- Track A: SBCLK Serial & Bring-up Loops ---
      ctrl_seqr_loop();
      sbrx_seqr_loop();
      phy_input_loop();
      sbrx_mon_loop();
      sb_serial_mon_loop();

      // --- Track B: LCLK D2D, UIRB, Completion & Control Monitor Loops ---
      d2d_input_loop();
      uirb_seqr_loop();
      uirb_mon_loop();
      sbrx_comp_mon_loop();
      ctrl_mon_loop();
    join_none
  endtask

  // =========================================================================
  // 6. TRACK A EXTERN PROTOTYPES (implemented in sbtx_top_sb_serial_impl.svh)
  // =========================================================================
  extern task ctrl_seqr_loop();
  extern task sbrx_seqr_loop();
  extern task phy_input_loop();
  extern task sbrx_mon_loop();
  extern task sb_serial_mon_loop();

  extern function void try_match_sb();
  extern function void flush_on_reset();
  extern function bit  is_drained();
  extern task          wait_for_drain(time timeout_ns = 100us);
  extern function void check_queue_empty(string q_name, int q_size);

  extern function void check_phase(uvm_phase phase);
  extern function void report_phase(uvm_phase phase);

  // =========================================================================
  // 7. TRACK B EXTERN PROTOTYPES (implemented in sbtx_top_sb_lclk_impl.svh)
  // =========================================================================
  extern task d2d_input_loop();
  extern task uirb_seqr_loop();
  extern task uirb_mon_loop();
  extern task sbrx_comp_mon_loop();
  extern task ctrl_mon_loop();

  extern function void try_match_comp();
  extern function void try_match_uirb();
  extern function logic [DATA_WIDTH-1:0] format_ur_comp(logic [DATA_WIDTH-1:0] req_hdr);

endclass

// =============================================================================
// PARALLEL IMPLEMENTATION FILES (Included outside class via extern methods)
// =============================================================================
`include "components/sbtx_top_sb_serial_impl.svh"
`include "components/sbtx_top_sb_lclk_impl.svh"

`endif // SBTX_TOP_SCOREBOARD_SVH
