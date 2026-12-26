`timescale 1ns/1ps
import Universal_pkg::*;

// =============================================================================
// Port-list copy of rtl/mb/rx/MB_RX.sv for standalone MB_RX top-level UVM TB.
// Identical internal hierarchy & logic to MB_RX.sv; replaces (top_if.mbrx MR_IF)
// with an explicit ANSI port list.
// =============================================================================
module MB_RX_ports #(
  parameter int FRAME_LENGTH   = 8,
  parameter int LFSR_WIDTH     = 23,
  parameter int R_D_SIZE_Bytes = 64
) (
  // Clocks & Reset
  input  logic                              mbclk,
  input  logic                              lclk,
  input  logic                              RST_n,

  // Mainband Physical Link Inputs (mbclk domain)
  input  logic                              RVLD_P,
  input  logic [NUM_LANES-1:0]              RD_P,

  // Controller / LTSM Configuration & Handshake Inputs (mbclk pre-synced)
  input  logic [4:0]                        Opcode_Sync,
  input  logic                              Width_Degrade_Update_Sync,
  input  logic [WIDTH_DEGRADE_LENGTH-1:0]   width_degrade2,
  input  logic                              Test_Resp_mb_Sync,

  // Controller Input (lclk domain)
  input  logic [ERROR_THRESHOLD_LENGTH-1:0] Error_Threshold,

  // Controller Bring-Up & Drain Status Outputs (lclk domain)
  output logic                              detec_succ,
  output logic                              valid_frame_error,
  output logic                              Comparison_Done,
  output logic [NUM_LANES-1:0]              faulty_lanes,
  output logic                              mb_rx_done,

  // RDI / D2D Adapter Payload Outputs (lclk domain)
  output logic [R_D_SIZE_Bytes-1:0][7:0]    pl_data,
  output logic                              pl_error,
  output logic                              pl_valid
);

  // Port aliases preserving internal MB_RX.sv naming
  logic                              CLK, LCLK;
  logic                              LRST_n;
  LTSM_states                        LTSM_State;
  logic                              Valid_Lane;
  logic [NUM_LANES-1:0]              Data_Lanes;
  logic                              Width_Degrade_Update;
  logic [WIDTH_DEGRADE_LENGTH-1:0]   Width_Degrade;
  logic                              Test_Resp;
  logic                              Detec_succ_lsyn;
  logic                              Valid_Frame_Error_lsyn;
  logic                              Comparison_Done_lsyn;
  logic [NUM_LANES-1:0]              Faulty_Lanes_lsyn;

  assign CLK                  = mbclk;
  assign LCLK                 = lclk;
  assign LRST_n               = RST_n;
  assign Valid_Lane           = RVLD_P;
  assign Data_Lanes           = RD_P;
  assign Width_Degrade_Update = Width_Degrade_Update_Sync;
  assign Width_Degrade        = width_degrade2;
  assign Test_Resp            = Test_Resp_mb_Sync;
  assign LTSM_State           = LTSM_states'(Opcode_Sync);

  assign detec_succ           = Detec_succ_lsyn;
  assign valid_frame_error    = Valid_Frame_Error_lsyn;
  assign Comparison_Done      = Comparison_Done_lsyn;
  assign faulty_lanes         = (~Faulty_Lanes_lsyn);

  // ************ Internal Signals **************** //

  // Valid_Checker
  logic Vchk_EN;
  logic Seq_Done;
  logic detec_succ_mb;
  logic valid_frame_error_mb;
  logic Chunk_Error_Free;
  logic Chunk_Errored;

  // LFSR
  logic Descr_EN;
  logic LFSR_SEL;
  logic [NUM_LANES-1:0] Descr_Data_Lanes;

  // PerLane_ID Generator
  logic [15:0] Lanes_IDs[NUM_LANES-1:0];

  // PerLane
  logic Comparison_Type;
  logic Data_Comparator_EN;
  logic Comparison_Done_mb;
  logic [NUM_LANES-1:0] faulty_lanes_mb;

  // Enable Generator
  logic Deserializer_EN1;
  logic Deserializer_EN2;
  logic Valid_Detected;

  // Demapper
  logic [W_D_SIZE-1:0] All_Lanes_bus;
  logic Full, Empty;

  // ************ Width_Degradation & Error_Threshold Update ************ //

  logic [WIDTH_DEGRADE_LENGTH-1:0]   Width_Degrade_reg;
  logic [ERROR_THRESHOLD_LENGTH-1:0] Error_Threshold_reg;

  always_ff @(posedge CLK or negedge RST_n) begin
    if (!RST_n) begin
      Width_Degrade_reg <= 'b0;
    end else begin
      if (LTSM_State == _RESET) begin
        Width_Degrade_reg <= All_Lanes;
      end else if (Width_Degrade_Update) begin
        Width_Degrade_reg <= Width_Degrade;
      end
    end
  end

  always_ff @(posedge CLK or negedge RST_n) begin
    if (!RST_n) begin
      Error_Threshold_reg <= 'b0;
    end else begin
      if (LTSM_State == _RESET) begin
        Error_Threshold_reg <= 'b0;
      end else if (Test_Resp) begin
        Error_Threshold_reg <= Error_Threshold;
      end
    end
  end

  // ************ Top-Level CDC Synchronizers ************ //

  toggle_synchronizer_MBRX toggle_synchronizer_U0 (
    .fast_clk (CLK),
    .slow_clk (LCLK),
    .f_rst_n  (RST_n),
    .s_rst_n  (LRST_n),
    .event_in (valid_frame_error_mb),
    .event_out(Valid_Frame_Error_lsyn)
  );

  toggle_synchronizer_MBRX toggle_synchronizer_U1 (
    .fast_clk (CLK),
    .slow_clk (LCLK),
    .f_rst_n  (RST_n),
    .s_rst_n  (LRST_n),
    .event_in (detec_succ_mb),
    .event_out(Detec_succ_lsyn)
  );

  Data_Sync_RA_MBRX #(.WIDTH(NUM_LANES)) Data_Sync_RA_U0 (
    .fast_clk  (CLK),
    .slow_clk  (LCLK),
    .fast_reset(RST_n),
    .slow_reset(LRST_n),
    .Req_Src   (Comparison_Done_mb),
    .Req_Syn   (Comparison_Done_lsyn),
    .fast_data (faulty_lanes_mb),
    .slow_data (Faulty_Lanes_lsyn)
  );

  // ************ Leaf Functional Submodules ************ //

  Valid_Checker_MBRX #(.FRAME_LENGTH(FRAME_LENGTH)) Valid_Checker_U0 (
    .CLK                 (CLK),
    .RST_n               (RST_n),
    .LTSM_State          (LTSM_State),
    .Sampled_Bit         (Valid_Lane),
    .Width_Degrade_Update(Width_Degrade_Update),
    .Width_Degrade       (Width_Degrade),
    .Valid_EN            (Vchk_EN),
    .Error_Threshold     (Error_Threshold_reg),
    .Seq_Done            (Seq_Done),
    .Detec_succ          (detec_succ_mb),
    .Valid_Frame_Error   (valid_frame_error_mb),
    .Chunk_Error_Free    (Chunk_Error_Free),
    .Chunk_Errored       (Chunk_Errored)
  );

  All_Lanes_LFSR_MBRX #(.LFSR_WIDTH(LFSR_WIDTH), .NUM_LANES(NUM_LANES)) All_Lanes_LFSR_U0 (
    .MB_CLK      (CLK),
    .RST_n       (RST_n),
    .Opcode_Synch(LTSM_State),
    .EN          (Descr_EN),
    .Data_In     (Data_Lanes),
    .SEL_3       (LFSR_SEL),
    .Data_Out    (Descr_Data_Lanes)
  );

  Per_Lane_MBRX #(.NUM_LANES(NUM_LANES)) Per_Lane_U0 (
    .CLK                 (CLK),
    .RST_n               (RST_n),
    .LTSM_State          (LTSM_State),
    .Width_Degrade_Update(Width_Degrade_Update),
    .Width_Degrade       (Width_Degrade),
    .Lanes_IDs           (Lanes_IDs),
    .LFSR_Pattern        (Descr_Data_Lanes),
    .Compare_ip          (Data_Lanes),
    .Error_Threshold     (Error_Threshold_reg),
    .Comparison_Type     (Comparison_Type),
    .Comparison_EN       (Data_Comparator_EN),
    .Comparison_Done     (Comparison_Done_mb),
    .Faulty_Lanes        (faulty_lanes_mb)
  );

  Per_Lane_ID_MBRX #(.NUM_LANES(NUM_LANES)) Per_Lane_ID_U0 (
    .Lanes_IDs(Lanes_IDs)
  );

  Enable_Generator_MBRX #(.NUM_LANES(NUM_LANES), .FRAME_LENGTH(FRAME_LENGTH)) Enable_Generator_U0 (
    .CLK                 (CLK),
    .RST_n               (RST_n),
    .LTSM_State          (LTSM_State),
    .Width_Degrade       (Width_Degrade_reg),
    .Width_Degrade_Update(Width_Degrade_Update),
    .Valid               (Valid_Lane),
    .Comparison_Done     (Comparison_Done_mb),
    .Test_Resp           (Test_Resp),
    .Vchk_EN             (Vchk_EN),
    .Descr_EN            (Descr_EN),
    .Valid_Frame_Error   (valid_frame_error_mb | Chunk_Errored),
    .Detec_succ          (detec_succ_mb | Chunk_Error_Free),
    .Valid_Detected      (Valid_Detected),
    .Deserializer_EN1    (Deserializer_EN1),
    .Deserializer_EN2    (Deserializer_EN2),
    .Data_Comparator_EN  (Data_Comparator_EN),
    .Comparison_Type     (Comparison_Type),
    .LFSR_SEL            (LFSR_SEL)
  );

  Demapper_MBRX #(.W_D_SIZE(W_D_SIZE), .R_D_SIZE_Bytes(R_D_SIZE_Bytes)) Demapper_U0 (
    .CLK                 (CLK),
    .LCLK                (LCLK),
    .R_RST_n             (RST_n),
    .L_RST_n             (LRST_n),
    .Ip_Bytes            (All_Lanes_bus),
    .width_degrade_update(Width_Degrade_Update),
    .Width_Degrade_reg   (Width_Degrade_reg),
    .Valid_Frame_Error   (Chunk_Errored),
    .Dete_Succ           (Chunk_Error_Free),
    .Deser_Done          (Seq_Done),
    .LTSM_State          (LTSM_State),
    .pl_data             (pl_data),
    .pl_error            (pl_error),
    .pl_valid            (pl_valid),
    .o_full              (Full),
    .Valid_Detected      (Valid_Detected),
    .MB_RX_Done          (mb_rx_done),
    .o_empty             (Empty)
  );

  All_Lanes_Deserializers_MBRX #(
    .FRAME_LENGTH(FRAME_LENGTH),
    .NUM_LANES   (NUM_LANES)
  ) All_Lanes_Deserializers_U0 (
    .CLK             (CLK),
    .RST_n           (RST_n),
    .Deserializer_EN1(Deserializer_EN1),
    .Deserializer_EN2(Deserializer_EN2),
    .Data_Lanes      (Descr_Data_Lanes),
    .All_Lanes       (All_Lanes_bus)
  );

endmodule
