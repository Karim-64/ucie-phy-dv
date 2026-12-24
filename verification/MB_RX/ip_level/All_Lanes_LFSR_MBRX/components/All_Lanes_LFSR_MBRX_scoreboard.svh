`ifndef ALL_LANES_LFSR_MBRX_SCOREBOARD_SVH
`define ALL_LANES_LFSR_MBRX_SCOREBOARD_SVH

class All_Lanes_LFSR_MBRX_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(All_Lanes_LFSR_MBRX_scoreboard)
  uvm_analysis_export#(All_Lanes_LFSR_MBRX_sequence_item)   sb_aimp;
  uvm_tlm_analysis_fifo#(All_Lanes_LFSR_MBRX_sequence_item) sb_fifo;

  // -------------------------------------------------------------------------
  //  Protocol-Golden Constants (UCIe + Thesis Specification)
  // -------------------------------------------------------------------------
  localparam int unsigned         MBTRAIN_UI_MAX  = 4095;      // 4096 UIs per MBTRAIN test (0..4095)
  localparam bit [LFSR_WIDTH-1:0] GALOIS_TAP_MASK = 23'h210125; // D0 + taps 2, 5, 8, 16, 21

  // Modulo-8 Seeds for Lanes 0..7 and 8..15
  static const bit [LFSR_WIDTH-1:0] SEED [0:7] = '{
    23'h1DBFBC, // Lane 0 / 8
    23'h0607BB, // Lane 1 / 9
    23'h1EC760, // Lane 2 / 10
    23'h18C0DB, // Lane 3 / 11
    23'h010F12, // Lane 4 / 12
    23'h19CFC9, // Lane 5 / 13
    23'h0277CE, // Lane 6 / 14
    23'h1BB807  // Lane 7 / 15
  };

  // -------------------------------------------------------------------------
  //  Black-Box Shadow State & Counters
  // -------------------------------------------------------------------------
  bit [LFSR_WIDTH-1:0] ref_lfsr [NUM_LANES]; // 16 shadow 23-bit Galois LFSRs
  LTSM_states          prev_opcode;          // Latched on first post-reset cycle
  bit                  post_rst_sync;        // 0 after RST_n=0, 1 once post-reset opcode latched
  int                  mbtrain_ui_cnt;       // UI index inside 4K-UI MBTRAIN test (0..4095)
  bit                  in_mbtrain_test;      // 1 while active inside an MBTRAIN 4K-UI burst

  int unsigned total_tx_cnt;
  int unsigned pass_cnt;
  int unsigned fail_cnt;

  function new(string name = "All_Lanes_LFSR_MBRX_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_aimp = new("sb_aimp", this);
    sb_fifo = new("sb_fifo", this);
    reload_seeds();
    prev_opcode     = _RESET;
    post_rst_sync   = 1'b0;
    mbtrain_ui_cnt  = 0;
    in_mbtrain_test = 1'b0;
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sb_aimp.connect(sb_fifo.analysis_export);
  endfunction

  // -------------------------------------------------------------------------
  //  Helper Functions: Galois LFSR Math & Seed Reload
  // -------------------------------------------------------------------------
  function automatic bit [LFSR_WIDTH-1:0] galois_next(bit [LFSR_WIDTH-1:0] s);
    bit [LFSR_WIDTH-1:0] nxt;
    nxt = (s << 1);
    if (s[LFSR_WIDTH-1])
      nxt ^= GALOIS_TAP_MASK;
    return nxt;
  endfunction

  function void reload_seeds();
    for (int i = 0; i < NUM_LANES; i++)
      ref_lfsr[i] = SEED[i % 8];
  endfunction

  function void advance_lfsrs();
    for (int i = 0; i < NUM_LANES; i++)
      ref_lfsr[i] = galois_next(ref_lfsr[i]);
  endfunction

  // -------------------------------------------------------------------------
  //  run_phase(): Protocol-Golden 0-Cycle Combinational Check + Post-Edge Advance
  // -------------------------------------------------------------------------
  task run_phase(uvm_phase phase);
    All_Lanes_LFSR_MBRX_sequence_item t;
    logic [NUM_LANES-1:0]             exp_Data_Out;

    super.run_phase(phase);

    forever begin
      sb_fifo.get(t);

      if (t == null) begin
        `uvm_error("ALL_LANES_LFSR_MBRX_SB", "Received a null transaction")
        continue;
      end

      exp_Data_Out = 'x;

      // Step 1 & 2: Async Reset / Zero-Latency Opcode_Synch Tracking
      if (t.RST_n === 1'b0) begin
        reload_seeds();
        mbtrain_ui_cnt  = 0;
        in_mbtrain_test = 1'b0;
        post_rst_sync   = 1'b0;
      end else if (!post_rst_sync) begin
        prev_opcode   = t.Opcode_Synch;
        post_rst_sync = 1'b1;
      end else if (t.Opcode_Synch !== prev_opcode) begin
        reload_seeds();
        mbtrain_ui_cnt  = 0;
        in_mbtrain_test = 1'b0;
        prev_opcode     = t.Opcode_Synch;
      end

      // Step 3: Combinational Output Prediction & 4-State Check
      if (t.EN === 1'b0) begin
        exp_Data_Out = t.Data_In;
      end else if (t.EN === 1'b1) begin
        for (int i = 0; i < NUM_LANES; i++)
          exp_Data_Out[i] = (t.SEL_3 ? 1'b0 : t.Data_In[i]) ^ ref_lfsr[i][LFSR_WIDTH-1];
      end

      total_tx_cnt++;
      if (t.Data_Out !== exp_Data_Out) begin
        fail_cnt++;
        `uvm_error("ALL_LANES_LFSR_MBRX_SB",
          $sformatf("Data_Out mismatch! Actual=0x%04h Expected=0x%04h (Diff=0x%04h) | mbtrain_ui_cnt=%0d | %s",
            t.Data_Out, exp_Data_Out, (t.Data_Out ^ exp_Data_Out), mbtrain_ui_cnt, t.convert2string()))
      end else begin
        pass_cnt++;
      end

      // Step 4: Post-Edge State Advance (do not advance while in reset)
      if (t.RST_n === 1'b0)
        continue;

      if (t.EN === 1'b1) begin
        if (t.SEL_3 === 1'b1) begin
          in_mbtrain_test = 1'b1;
          if (mbtrain_ui_cnt == MBTRAIN_UI_MAX) begin
            reload_seeds();
            mbtrain_ui_cnt = 0;
          end else begin
            advance_lfsrs();
            mbtrain_ui_cnt++;
          end
        end else if (t.SEL_3 === 1'b0) begin
          in_mbtrain_test = 1'b0;
          mbtrain_ui_cnt  = 0;
          advance_lfsrs();
        end
      end else if (t.EN === 1'b0 && (in_mbtrain_test || t.SEL_3 === 1'b1)) begin
        reload_seeds();
        mbtrain_ui_cnt  = 0;
        in_mbtrain_test = 1'b0;
      end
    end
  endtask

  // -------------------------------------------------------------------------
  //  report_phase(): Scoreboard Summary Statistics
  // -------------------------------------------------------------------------
  function void report_phase(uvm_phase phase);
    string status_str;
    super.report_phase(phase);

    if (total_tx_cnt == 0) begin
      status_str = "NO TRANSACTIONS CHECKED";
      `uvm_warning(get_type_name(), "Scoreboard did not check any transactions!")
    end else if (fail_cnt == 0) begin
      status_str = "PASSED";
    end else begin
      status_str = "FAILED";
    end

    `uvm_info(get_type_name(),
      $sformatf({
        "\n==================================================\n",
        "  All_Lanes_LFSR_MBRX SCOREBOARD SUMMARY [%s]\n",
        "==================================================\n",
        "  Total Checked : %0d\n",
        "  Passed        : %0d\n",
        "  Failed        : %0d\n",
        "=================================================="
      }, status_str, total_tx_cnt, pass_cnt, fail_cnt),
      UVM_LOW)
  endfunction
endclass

`endif // ALL_LANES_LFSR_MBRX_SCOREBOARD_SVH
