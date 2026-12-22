`timescale 1ns/1ps
// ==============================================================================
// SystemVerilog Assertions (SVA) Bind Module for Decoder_SBTX
// ==============================================================================
module Decoder_SBTX_sva #(
  parameter NC = 32
) (
  input logic CLK,
  input logic RST_n,
  input logic [2:0] state,
  input logic Progress_Stop,
  input logic Credit,
  input logic [1:0] Sel,
  input logic [2*NC-1:0] Output_Message,
  input logic RD_EN,
  input logic Empty_Flag,
  input logic [2*NC-1:0] Interface_Message,
  input logic Data_Marker_Out,
  input logic Reg_Acc_Marker_Out,
  input logic Reg_Acc_Data_Marker_Out,
  input logic Comp_Marker_Out,
  input logic rd_ack,
  input logic Data_Marker,
  input logic Comp_Marker,
  input logic D2D_En,
  input logic D2D_Resend_Req,
  input logic [7:0] UIRB_BE,
  input logic UIRB_WR_EN,
  input logic UIRB_RD_EN,
  input logic [23:0] UIRB_Addr,
  input logic UIRB_Done,
  input logic [2*NC-1:0] UIRB_Resp
);

  default clocking cb @(posedge CLK);
  endclocking

  default disable iff (RST_n !== 1'b1);

  // ----------------------------------------------------------------------------
  // 1. Async Reset Behavior
  // ----------------------------------------------------------------------------
  always_comb begin
    if (RST_n === 1'b0) begin
      a_rst_outputs: assert final (
        !UIRB_WR_EN && !UIRB_RD_EN && (UIRB_Addr == '0) && (UIRB_BE == '0) &&
        !Credit && (Sel == 2'b00) && !D2D_En && !Data_Marker && !Comp_Marker && (Output_Message == '0)
      );
      c_rst_outputs: cover final (
        !UIRB_WR_EN && !UIRB_RD_EN && (UIRB_Addr == '0) && (UIRB_BE == '0) &&
        !Credit && (Sel == 2'b00) && !D2D_En && !Data_Marker && !Comp_Marker && (Output_Message == '0)
      );
    end
  end

  // ----------------------------------------------------------------------------
  // 2. Decoder Output X-Checks & Validity
  // ----------------------------------------------------------------------------
  property p_ctrl_no_x;
    !$isunknown({RD_EN, Credit, Sel, Data_Marker, Comp_Marker, D2D_En, UIRB_WR_EN, UIRB_RD_EN, UIRB_Addr, UIRB_BE});
  endproperty
  a_ctrl_no_x: assert property (p_ctrl_no_x);
  c_ctrl_no_x: cover property  (p_ctrl_no_x);

  property p_output_msg_no_x;
    (Sel != 2'b00 || UIRB_WR_EN) |-> !$isunknown(Output_Message);
  endproperty
  a_output_msg_no_x: assert property (p_output_msg_no_x);
  c_output_msg_no_x: cover property  (p_output_msg_no_x);

  property p_sel_valid;
    Sel != 2'b11;
  endproperty
  a_sel_valid: assert property (p_sel_valid);
  c_sel_valid: cover property  (p_sel_valid);

  // ----------------------------------------------------------------------------
  // 3. FIFO Read, PE, Demux & Credit Protocol Rules
  // ----------------------------------------------------------------------------
  property p_no_rd_when_empty;
    Empty_Flag |-> !RD_EN;
  endproperty
  a_no_rd_when_empty: assert property (p_no_rd_when_empty);
  c_no_rd_when_empty: cover property  (p_no_rd_when_empty);

  property p_d2d_en_sel;
    D2D_En |-> (Sel == 2'b01);
  endproperty
  a_d2d_en_sel: assert property (p_d2d_en_sel);
  c_d2d_en_sel: cover property  (p_d2d_en_sel);

  property p_credit_single_cycle;
    Credit |=> !Credit;
  endproperty
  a_credit_single_cycle: assert property (p_credit_single_cycle);
  c_credit_single_cycle: cover property  (p_credit_single_cycle);

  // ----------------------------------------------------------------------------
  // 4. UIRB Protocol Rules
  // ----------------------------------------------------------------------------
  property p_uirb_rd_wr_mutex;
    !(UIRB_RD_EN && UIRB_WR_EN);
  endproperty
  a_uirb_rd_wr_mutex: assert property (p_uirb_rd_wr_mutex);
  c_uirb_rd_wr_mutex: cover property  (p_uirb_rd_wr_mutex);

  property p_uirb_rd_single_cycle;
    UIRB_RD_EN |=> !UIRB_RD_EN;
  endproperty
  a_uirb_rd_single_cycle: assert property (p_uirb_rd_single_cycle);
  c_uirb_rd_single_cycle: cover property  (p_uirb_rd_single_cycle);

  property p_uirb_wr_single_cycle;
    UIRB_WR_EN |=> !UIRB_WR_EN;
  endproperty
  a_uirb_wr_single_cycle: assert property (p_uirb_wr_single_cycle);
  c_uirb_wr_single_cycle: cover property  (p_uirb_wr_single_cycle);

  property p_uirb_wr_sel;
    UIRB_WR_EN |-> (Sel == 2'b00);
  endproperty
  a_uirb_wr_sel: assert property (p_uirb_wr_sel);
  c_uirb_wr_sel: cover property  (p_uirb_wr_sel);

  property p_uirb_idle_addr_be_zero;
    (!UIRB_RD_EN && !UIRB_WR_EN) |-> (UIRB_Addr == '0 && UIRB_BE == '0);
  endproperty
  a_uirb_idle_addr_be_zero: assert property (p_uirb_idle_addr_be_zero);
  c_uirb_idle_addr_be_zero: cover property  (p_uirb_idle_addr_be_zero);

  property p_uirb_rd_be_zero;
    UIRB_RD_EN |-> (UIRB_BE == '0);
  endproperty
  a_uirb_rd_be_zero: assert property (p_uirb_rd_be_zero);
  c_uirb_rd_be_zero: cover property  (p_uirb_rd_be_zero);

  property p_uirb_done_to_cmpl;
    UIRB_Done |=> (Sel == 2'b10);
  endproperty
  a_uirb_done_to_cmpl: assert property (p_uirb_done_to_cmpl);
  c_uirb_done_to_cmpl: cover property  (p_uirb_done_to_cmpl);

  // ----------------------------------------------------------------------------
  // 5. Environment / Input Protocol Assertions
  // ----------------------------------------------------------------------------
  property p_env_ctrl_no_x;
    !$isunknown({state, Progress_Stop, Empty_Flag, rd_ack, D2D_Resend_Req, UIRB_Done});
  endproperty
  a_env_ctrl_no_x: assert property (p_env_ctrl_no_x);
  c_env_ctrl_no_x: cover property  (p_env_ctrl_no_x);

  property p_env_fifo_ack_no_x;
    rd_ack |-> !$isunknown({Interface_Message, Data_Marker_Out, Reg_Acc_Marker_Out, Reg_Acc_Data_Marker_Out, Comp_Marker_Out});
  endproperty
  a_env_fifo_ack_no_x: assert property (p_env_fifo_ack_no_x);
  c_env_fifo_ack_no_x: cover property  (p_env_fifo_ack_no_x);

  property p_env_markers_mutex;
    rd_ack |-> !(Comp_Marker_Out && Reg_Acc_Marker_Out);
  endproperty
  a_env_markers_mutex: assert property (p_env_markers_mutex);
  c_env_markers_mutex: cover property  (p_env_markers_mutex);

  property p_env_rar_dm_implies_rar;
    (rd_ack && Reg_Acc_Data_Marker_Out) |-> (Reg_Acc_Marker_Out && !Comp_Marker_Out);
  endproperty
  a_env_rar_dm_implies_rar: assert property (p_env_rar_dm_implies_rar);
  c_env_rar_dm_implies_rar: cover property  (p_env_rar_dm_implies_rar);

  property p_env_comp_no_rar;
    (rd_ack && Comp_Marker_Out) |-> (!Reg_Acc_Marker_Out && !Reg_Acc_Data_Marker_Out);
  endproperty
  a_env_comp_no_rar: assert property (p_env_comp_no_rar);
  c_env_comp_no_rar: cover property  (p_env_comp_no_rar);

  property p_env_uirb_done_no_x_resp;
    UIRB_Done |-> !$isunknown(UIRB_Resp);
  endproperty
  a_env_uirb_done_no_x_resp: assert property (p_env_uirb_done_no_x_resp);
  c_env_uirb_done_no_x_resp: cover property  (p_env_uirb_done_no_x_resp);

endmodule : Decoder_SBTX_sva
