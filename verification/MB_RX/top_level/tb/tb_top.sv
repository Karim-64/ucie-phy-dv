`timescale 1ns/1ps

module tb_top;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import Universal_pkg::*;
  import mbrx_top_pkg::*;

  // ============================================================================
  // 1. Clock Generation (Independent MBCLK & LCLK Domains)
  //    MBCLK ~ 2.0 GHz (0.5 ns period) | LCLK = 1.0 GHz (1.0 ns period)
  // ============================================================================
  logic mbclk = 1'b0;
  logic lclk  = 1'b0;

  always #0.25 mbclk = ~mbclk;
  always #0.50 lclk  = ~lclk;

  // ============================================================================
  // 2. Virtual Interfaces (11 Strict Single-Clock-Domain Interfaces)
  // ============================================================================

  // --- MBCLK Domain (5 Reused Leaf Interfaces; vchk_if taps internal glue regs) ---
  Enable_Generator_MBRX_if         #(.NUM_LANES(16), .FRAME_LENGTH(8))             en_gen_if   (.CLK(mbclk));
  per_lane_mbrx_if                 #(.NUM_LANES(16))                               per_lane_if (.CLK(mbclk));
  valid_checker_mbrx_vc_if         #(.FRAME_LENGTH(8))                             vchk_if     (.CLK(mbclk));
  All_Lanes_LFSR_MBRX_if           #(.LFSR_WIDTH(23), .NUM_LANES(16))              lfsr_if     (.MB_CLK(mbclk));
  all_lanes_deserializers_mbrx_if  #(.FRAME_LENGTH(8), .NUM_LANES(16), .W_D_SIZE(128)) deser_if (.CLK(mbclk));

  // --- LCLK Domain (4 Reused Reactive Output Interfaces + 1 Active Err-Thresh/Faulty) ---
  Demapper_MBRX_lclk_out_if        #(.W_D_SIZE(128), .R_D_SIZE_Bytes(64))          demapper_lclk_if (.LCLK(lclk));
  toggle_synchronizer_slow_if                                                      vfe_sync_if      (.slow_clk(lclk));
  toggle_synchronizer_slow_if                                                      detec_sync_if    (.slow_clk(lclk));
  data_sync_ra_mbrx_if             #(.WIDTH(16))                                   data_sync_ra_if  (.fast_clk(mbclk), .slow_clk(lclk));
  mbrx_top_err_thresh_faulty_if    #(.NUM_LANES(16), .ERROR_THRESHOLD_LENGTH(16))  err_thresh_if    (.LCLK(lclk));

  // --- Unused Elaboration Placeholders for Demapper_MBRX_pkg (QuestaSim vsim-8451) ---
  // Demapper_MBRX_pkg declares virtual handles for its standalone IP-level internal
  // agents; these unattached instances satisfy QuestaSim virtual-interface resolution
  // without instantiating or wiring any ignored internal Demapper/FIFO/Timer agents.
  Demapper_MBRX_mb_in_if           #(.W_D_SIZE(128), .R_D_SIZE_Bytes(64))          _unused_demapper_mb_if (.CLK(1'b0));
  async_fifo_mbrx_if               #(.W_D_SIZE(128), .R_D_SIZE_Bytes(64))          _unused_async_fifo_if  (.i_w_clk(1'b0), .i_r_clk(1'b0));
  Timer_MBRX_if                    #(.NO_OF_CYCLES(Demapper_MBRX_pkg::NO_OF_CYCLES)) _unused_timer_if     (.clk(1'b0));
  wr_control_if                    #(.W_D_SIZE(128), .WIDTH_DEGRADE_LENGTH(3))     _unused_wr_ctrl_if     (.CLK(1'b0));
  toggle_synchronizer_fast_if                                                      _unused_toggle_fast_if (.fast_clk(1'b0));

  // ============================================================================
  // 3. DUT Instantiation (Port-List Copy of MB_RX.sv)
  //    Single-driver ownership:
  //      - en_gen_if     drives: RST_n, Opcode_Sync, RVLD_P, Test_Resp_mb_Sync
  //      - per_lane_if   drives: RD_P, width_degrade2, Width_Degrade_Update_Sync
  //      - err_thresh_if drives: Error_Threshold
  // ============================================================================
  MB_RX_ports #(
    .FRAME_LENGTH  (8),
    .LFSR_WIDTH    (23),
    .R_D_SIZE_Bytes(64)
  ) dut (
    // Clocks & Reset
    .mbclk                    (mbclk),
    .lclk                     (lclk),
    .RST_n                    (en_gen_if.RST_n),

    // Mainband Physical Link Inputs (mbclk)
    .RVLD_P                   (en_gen_if.Valid),
    .RD_P                     (per_lane_if.Compare_ip),

    // Controller / LTSM Configuration & Handshake Inputs (mbclk pre-synced)
    .Opcode_Sync              (en_gen_if.LTSM_State),
    .Width_Degrade_Update_Sync(per_lane_if.Width_Degrade_Update),
    .width_degrade2           (per_lane_if.Width_Degrade),
    .Test_Resp_mb_Sync        (en_gen_if.Test_Resp),

    // Controller Input (lclk)
    .Error_Threshold          (err_thresh_if.Error_Threshold),

    // Controller Bring-Up & Drain Status Outputs (lclk)
    .detec_succ               (detec_sync_if.event_out),
    .valid_frame_error        (vfe_sync_if.event_out),
    .Comparison_Done          (data_sync_ra_if.Req_Syn),
    .faulty_lanes             (err_thresh_if.faulty_lanes),
    .mb_rx_done               (demapper_lclk_if.mb_rx_done),

    // RDI / D2D Adapter Payload Outputs (lclk)
    .pl_data                  (demapper_lclk_if.pl_data),
    .pl_error                 (demapper_lclk_if.pl_error),
    .pl_valid                 (demapper_lclk_if.pl_valid)
  );

  // ============================================================================
  // 4. Passive Internal Monitor Taps (Read-Only Connections to Leaf Interfaces)
  // ============================================================================

  // 4.1 Enable_Generator_U0 outputs -> en_gen_if monitor clocking block
  assign en_gen_if.Vchk_EN            = dut.Vchk_EN;
  assign en_gen_if.Descr_EN           = dut.Descr_EN;
  assign en_gen_if.Deserializer_EN1   = dut.Deserializer_EN1;
  assign en_gen_if.Deserializer_EN2   = dut.Deserializer_EN2;
  assign en_gen_if.Data_Comparator_EN = dut.Data_Comparator_EN;
  assign en_gen_if.Valid_Detected     = dut.Valid_Detected;
  assign en_gen_if.Comparison_Type    = dut.Comparison_Type;
  assign en_gen_if.LFSR_SEL           = dut.LFSR_SEL;

  // 4.2 Per_Lane_U0 outputs -> per_lane_if monitor clocking block
  assign per_lane_if.Comparison_Done  = dut.Comparison_Done_mb;
  assign per_lane_if.Faulty_Lanes     = dut.faulty_lanes_mb;

  // 4.3 Valid_Checker_U0 passive tap (reused to also sample internal Width_Degrade_reg & Error_Threshold_reg)
  assign vchk_if.rst_n                = dut.RST_n;
  always @(*) vchk_if.ltsm_state      = dut.LTSM_State; // var in valid_checker_mbrx_vc_if
  assign vchk_if.sampled_bit          = dut.Valid_Lane;
  assign vchk_if.valid_en             = dut.Vchk_EN;
  assign vchk_if.width_degrade_update = dut.Width_Degrade_Update;
  assign vchk_if.width_degrade        = dut.Width_Degrade_reg;
  assign vchk_if.error_threshold      = dut.Error_Threshold_reg;
  assign vchk_if.seq_done             = dut.Seq_Done;
  assign vchk_if.detec_succ           = dut.detec_succ_mb;
  assign vchk_if.valid_frame_error    = dut.valid_frame_error_mb;
  assign vchk_if.chunk_error_free     = dut.Chunk_Error_Free;
  assign vchk_if.chunk_errored        = dut.Chunk_Errored;

  // 4.4 All_Lanes_LFSR_U0 passive output tap
  assign lfsr_if.Data_Out             = dut.Descr_Data_Lanes;

  // 4.5 All_Lanes_Deserializers_U0 passive output tap
  assign deser_if.All_Lanes           = dut.All_Lanes_bus;

  // 4.6 LCLK reactive output interface reset & internal taps
  //     Note: Async FIFO o_empty/o_full are ignored per agreed architecture.
  assign demapper_lclk_if.l_rst_n     = dut.LRST_n;
  assign demapper_lclk_if.o_empty     = 1'b0;
  assign vfe_sync_if.s_rst_n          = dut.LRST_n;
  assign detec_sync_if.s_rst_n        = dut.LRST_n;
  assign data_sync_ra_if.slow_data    = dut.Faulty_Lanes_lsyn;

  // ============================================================================
  // 5. SVA Bind Instance
  // ============================================================================
  bind MB_RX_ports mbrx_top_sva #(
    .FRAME_LENGTH  (FRAME_LENGTH),
    .LFSR_WIDTH    (LFSR_WIDTH),
    .R_D_SIZE_Bytes(R_D_SIZE_Bytes)
  ) u_mbrx_top_sva (
    .mbclk                    (mbclk),
    .lclk                     (lclk),
    .RST_n                    (RST_n),
    .RVLD_P                   (RVLD_P),
    .RD_P                     (RD_P),
    .Opcode_Sync              (Opcode_Sync),
    .Width_Degrade_Update_Sync(Width_Degrade_Update_Sync),
    .width_degrade2           (width_degrade2),
    .Test_Resp_mb_Sync        (Test_Resp_mb_Sync),
    .Error_Threshold          (Error_Threshold),
    .Width_Degrade_reg        (Width_Degrade_reg),
    .Error_Threshold_reg      (Error_Threshold_reg),
    .Lanes_IDs                (Lanes_IDs),
    .valid_frame_error_mb     (valid_frame_error_mb),
    .detec_succ_mb            (detec_succ_mb),
    .Comparison_Done_mb       (Comparison_Done_mb),
    .faulty_lanes_mb          (faulty_lanes_mb),
    .Faulty_Lanes_lsyn        (Faulty_Lanes_lsyn),
    .detec_succ               (detec_succ),
    .valid_frame_error        (valid_frame_error),
    .Comparison_Done          (Comparison_Done),
    .faulty_lanes             (faulty_lanes),
    .mb_rx_done               (mb_rx_done),
    .pl_data                  (pl_data),
    .pl_error                 (pl_error),
    .pl_valid                 (pl_valid)
  );

  // ============================================================================
  // 6. UVM Config DB Registration & Test Launch
  // ============================================================================
  initial begin
    uvm_config_db#(virtual Enable_Generator_MBRX_if#(16, 8))::set(
      null, "uvm_test_top", "EN_GEN_VIF", en_gen_if);
    uvm_config_db#(virtual per_lane_mbrx_if#(16))::set(
      null, "uvm_test_top", "PER_LANE_VIF", per_lane_if);
    uvm_config_db#(virtual valid_checker_mbrx_vc_if#(8))::set(
      null, "uvm_test_top", "VCHK_VIF", vchk_if);
    uvm_config_db#(virtual All_Lanes_LFSR_MBRX_if#(23, 16))::set(
      null, "uvm_test_top", "LFSR_VIF", lfsr_if);
    uvm_config_db#(virtual all_lanes_deserializers_mbrx_if#(8, 16, 128))::set(
      null, "uvm_test_top", "DESER_VIF", deser_if);
    uvm_config_db#(virtual Demapper_MBRX_lclk_out_if#(128, 64))::set(
      null, "uvm_test_top", "DEMAPPER_LCLK_VIF", demapper_lclk_if);
    uvm_config_db#(virtual toggle_synchronizer_slow_if#())::set(
      null, "uvm_test_top", "VFE_SYNC_VIF", vfe_sync_if);
    uvm_config_db#(virtual toggle_synchronizer_slow_if#())::set(
      null, "uvm_test_top", "DETEC_SYNC_VIF", detec_sync_if);
    uvm_config_db#(virtual data_sync_ra_mbrx_if#(16))::set(
      null, "uvm_test_top", "DATA_SYNC_RA_VIF", data_sync_ra_if);
    uvm_config_db#(virtual mbrx_top_err_thresh_faulty_if#(16, 16))::set(
      null, "uvm_test_top", "ERR_THRESH_VIF", err_thresh_if);

    run_test("mbrx_top_base_test");
  end

endmodule : tb_top
