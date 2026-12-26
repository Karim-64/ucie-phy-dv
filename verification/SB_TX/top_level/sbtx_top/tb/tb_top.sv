`timescale 1ns/1ps
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import sbtx_top_pkg::*;

  bit LCLK;
  bit SBCLK;

  // Clock generator(s)
  initial begin
    LCLK = 0;
    forever begin
      #2 LCLK = ~LCLK;
    end
  end
  
  initial begin
    SBCLK = 0;
    forever begin
      #5 SBCLK = ~SBCLK;
    end
  end

  // Interface instantiations for agents 
  sbtx_top_ctrl_if      #(.NC(NC), .FIFO_DEPTH(FIFO_DEPTH), .DATA_WIDTH(DATA_WIDTH)) ctrl_if (.LCLK(LCLK));
  sbtx_top_sbrx_if      #(.NC(NC), .FIFO_DEPTH(FIFO_DEPTH), .DATA_WIDTH(DATA_WIDTH)) sbrx_if (.SBCLK(SBCLK));
  sbtx_top_sbrx_comp_if #(.NC(NC), .FIFO_DEPTH(FIFO_DEPTH), .DATA_WIDTH(DATA_WIDTH)) sbrx_comp_if (.LCLK(LCLK));
  sbtx_top_sb_serial_if #(.NC(NC), .FIFO_DEPTH(FIFO_DEPTH), .DATA_WIDTH(DATA_WIDTH)) sb_serial_if (.SBCLK(SBCLK));

  // Interface instantiations for active/reactive sub_envs (boundary)
  // wr_control_sbtx_if and the D2D pe_sbtx_in_if are bound inside the DUT (see binds below)
  wire                lp_cfg_vld_w;
  wire [NC-1:0]       lp_cfg_w;
  wire                phy_resend_req_w;
  Decoder_SBTX_uirb_if #(.NC(NC))                 decoder_uirb_if   (.clk(LCLK));
  pe_sbtx_in_if #(.DATA_WIDTH(DATA_WIDTH)) pe_sbtx_in_phy_if (
    .clk(LCLK),
    .rst_n(ctrl_if.RST_n), 
    .en(), 
    .data_marker(), 
    .comp_marker(), 
    .data(), 
    .resend_req(phy_resend_req_w)
  );

  // Mirror PE backpressure onto ctrl_if so top_status_out_mon observes it
  assign ctrl_if.PHY_Resend_Req = phy_resend_req_w;

  // DUT instantiation
  SB_TX_Top #(
    .NC(NC),
    .FIFO_DEPTH(FIFO_DEPTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) dut (
    .LCLK(LCLK),
    .SBCLK(SBCLK),
    .RST_n(ctrl_if.RST_n),
    .SB_RST_n(sbrx_if.SB_RST_n),

    .lp_cfg_vld(lp_cfg_vld_w),
    .lp_cfg(lp_cfg_w),

    .State(ctrl_if.State),
    .Send_Pattern(ctrl_if.Send_Pattern),
    .Progress_Stop(ctrl_if.Progress_Stop),
    
    .Encoder_Mess_Valid(pe_sbtx_in_phy_if.en),
    .Encoder_Message(pe_sbtx_in_phy_if.data),
    .PHY_Data_Marker(pe_sbtx_in_phy_if.data_marker),
    .PHY_Resend_Req(phy_resend_req_w),

    .UIRB_Done(decoder_uirb_if.uirb_done),
    .UIRB_Resp(decoder_uirb_if.uirb_resp),
    .UIRB_RD_EN(decoder_uirb_if.uirb_rd_en),
    .UIRB_WR_EN(decoder_uirb_if.uirb_wr_en),
    .UIRB_Addr(decoder_uirb_if.uirb_addr),
    .UIRB_Data(decoder_uirb_if.uirb_data),
    .UIRB_BE(decoder_uirb_if.uirb_be),

    .pl_cfg_crd(ctrl_if.pl_cfg_crd),
    .UIE(ctrl_if.UIE),

    .SBTX_CLK(sb_serial_if.SBTX_CLK),
    .SBTX_DATA(sb_serial_if.SBTX_DATA),

    .Comp_Vld(sbrx_comp_if.Comp_Vld),
    .Completion_Message(sbrx_comp_if.Completion_Message),

    .Pattern_Done_Synch(ctrl_if.Pattern_Done_Synch),
    .Ser_Done(ctrl_if.Ser_Done),

    .Pattern_Detected(sbrx_if.Pattern_Detected),
    .Pattern_Done(sbrx_if.Pattern_Done)
  );

  // Direct passive interface binds
  // WR_Control_U0 outputs + lp_cfg drive path (explicit names; RST_n left to ctrl agent)
  bind WR_Control_SBTX wr_control_sbtx_if #(.NC(NC)) u_wr_control_if (
    .CLK                (CLK),
    .RST_n              (RST_n),
    .lp_cfg_vld         (lp_cfg_vld),
    .lp_cfg             (lp_cfg),
    .Interface_Message  (Interface_Message),
    .Data_Marker        (Data_Marker),
    .Reg_Acc_Marker     (Reg_Acc_Marker),
    .Reg_Acc_Data_Marker(Reg_Acc_Data_Marker),
    .Comp_Marker        (Comp_Marker),
    .Req_Resp_Marker    (Req_Resp_Marker),
    .Error_Handler      (Error_Handler),
    .FIFO_WR            (FIFO_WR),
    .UIE                (UIE)
  );

  bind Priority_Encoder_SBTX pe_sbtx_in_if #(.DATA_WIDTH(DATA_WIDTH)) u_pe_d2d_if (
    .clk        (CLK),
    .rst_n      (RST_n),
    .en         (D2D_En),
    .data_marker(Data_Marker_D2D),
    .comp_marker(Comp_Marker_D2D),
    .data       (D2D_Data),
    .resend_req (D2D_Resend_Req)
  );

  bind Priority_Encoder_SBTX pe_sbtx_out_if #(.DATA_WIDTH(DATA_WIDTH)) u_pe_out_if (
    .clk           (CLK),
    .fifo_wr       (FIFO_WR),
    .fifo_data     (FIFO_Data),
    .data_marker   (Data_Marker),
    .d2d_phy_marker(D2D_PHY_Marker),
    .comp_marker   (Comp_Marker)
  );

  bind FIFO_SBTX FIFO_SBTX_if #(    .FIFO_WIDTH(FIFO_WIDTH),
    .FIFO_DEPTH(64)
  ) u_fifo_if (
    .clk                    (clk),
    .rst_n                  (rst_n),
    .wr_en                  (wr_en),
    .rd_en                  (rd_en),
    .data_in                (data_in),
    .data_marker            (Data_Marker),
    .reg_acc_marker         (Reg_Acc_Marker),
    .reg_acc_data_marker    (Reg_Acc_Data_Marker),
    .comp_marker            (Comp_Marker),
    .req_resp_marker        (Req_Resp_Marker),
    .data_out               (data_out),
    .data_marker_out        (Data_Marker_Out),
    .reg_acc_marker_out     (Reg_Acc_Marker_Out),
    .reg_acc_data_marker_out(Reg_Acc_Data_Marker_Out),
    .comp_marker_out        (Comp_Marker_Out),
    .empty                  (empty),
    .rd_ack                 (rd_ack)
  );

  // Bound at SB_TX_Top so Sel, Output_Message, UIRB_Data (demux_U0.dout0), and Credit are all in scope
  bind Decoder_SBTX Decoder_SBTX_fifo_if #(.NC(NC)) u_dec_fifo_if (
    .clk                    (CLK),
    .rd_en                  (RD_EN),
    .empty_flag             (Empty_Flag),
    .interface_message      (Interface_Message),
    .data_marker_out        (Data_Marker_Out),
    .reg_acc_marker_out     (Reg_Acc_Marker_Out),
    .reg_acc_data_marker_out(Reg_Acc_Data_Marker_Out),
    .comp_marker_out        (Comp_Marker_Out),
    .rd_ack                 (rd_ack)
  );

  bind Decoder_SBTX Decoder_SBTX_pe_if #(.NC(NC)) u_dec_pe_if (
    .clk           (CLK),
    .data_marker   (Data_Marker),
    .comp_marker   (Comp_Marker),
    .d2d_en        (D2D_En),
    .d2d_resend_req(D2D_Resend_Req)
  );

  bind SB_TX_Top Decoder_SBTX_demux_if #(.NC(NC)) u_dec_demux_if (
    .clk           (LCLK),
    .sel           (Sel),
    .output_message(Output_Message),
    .dout0         (UIRB_Data),
    .credit        (Credit)
  );



  bind TX_FSM_SBTX fsm_sbtx_if u_fsm_if (.*);

  // Unused IP-level interfaces (static clock 1'b0, unconnected) solely to satisfy
  // QuestaSim's static virtual-interface resolution (vsim-8451) for disabled/passive agents
  Decoder_SBTX_control_if #(.NC(NC)) u_unused_dec_ctrl_if (
    .clk          (1'b0),
    .rst_n        (),
    .state        (),
    .progress_stop()
  );
  fifo_bfm_if u_unused_fifo_bfm_if (.CLK(1'b0));

  // SVA bind 
  bind SB_TX_Top sbtx_top_sva #(
    .NC(NC),
    .FIFO_DEPTH(FIFO_DEPTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) u_sbtx_top_sva (
    .LCLK(LCLK),
    .SBCLK(SBCLK),
    .RST_n(RST_n),
    .State(State),
    .Send_Pattern(Send_Pattern),
    .Progress_Stop(Progress_Stop),
    .pl_cfg_crd(pl_cfg_crd),
    .UIE(UIE),
    .PHY_Resend_Req(PHY_Resend_Req),
    .Pattern_Done_Synch(Pattern_Done_Synch),
    .Ser_Done(Ser_Done),
    .Comp_Vld(Comp_Vld),
    .Completion_Message(Completion_Message),
    .SB_RST_n(SB_RST_n),
    .Pattern_Detected(Pattern_Detected),
    .Pattern_Done(Pattern_Done),
    .SBTX_CLK(SBTX_CLK),
    .SBTX_DATA(SBTX_DATA)
  );

  // Config DB & test start
  initial begin
    // Top-level new agents
    uvm_config_db#(virtual sbtx_top_ctrl_if#(NC, FIFO_DEPTH, DATA_WIDTH))::set(
        null, "uvm_test_top", "SBTX_TOP_CTRL_VIF", ctrl_if);
    uvm_config_db#(virtual sbtx_top_sbrx_if#(NC, FIFO_DEPTH, DATA_WIDTH))::set(
        null, "uvm_test_top", "SBTX_TOP_SBRX_SBINIT_VIF", sbrx_if);
    uvm_config_db#(virtual sbtx_top_sbrx_comp_if#(NC, FIFO_DEPTH, DATA_WIDTH))::set(
        null, "uvm_test_top", "SBTX_TOP_SBRX_COMP_VIF", sbrx_comp_if);
    uvm_config_db#(virtual sbtx_top_sb_serial_if#(NC, FIFO_DEPTH, DATA_WIDTH))::set(
        null, "uvm_test_top", "SBTX_TOP_SB_SERIAL_VIF", sb_serial_if);

    // Reused boundary interfaces (active/reactive)
    uvm_config_db#(virtual wr_control_sbtx_if#(NC))::set(
        null, "uvm_test_top", "WR_CONTROL_SBTX_VIF", dut.WR_Control_U0.u_wr_control_if);
    uvm_config_db#(virtual Decoder_SBTX_uirb_if#(NC))::set(
        null, "uvm_test_top", "DECODER_SBTX_UIRB_VIF", decoder_uirb_if);
    uvm_config_db#(virtual pe_sbtx_in_if#(DATA_WIDTH))::set(
        null, "uvm_test_top", "PE_SBTX_PHY_VIF", pe_sbtx_in_phy_if);
    uvm_config_db#(virtual pe_sbtx_in_if#(DATA_WIDTH))::set(
        null, "uvm_test_top", "PE_SBTX_D2D_VIF", dut.Priority_Encoder_U0.u_pe_d2d_if);

    // Directly bound passive interfaces (output-only white-box sub-envs)
    uvm_config_db#(virtual FIFO_SBTX_if#(DATA_WIDTH, FIFO_DEPTH))::set(
        null, "uvm_test_top", "FIFO_SBTX_VIF", dut.FIFO_U0.u_fifo_if);
    uvm_config_db#(virtual Decoder_SBTX_fifo_if#(NC))::set(
        null, "uvm_test_top", "DECODER_SBTX_FIFO_VIF", dut.Decoder_U0.u_dec_fifo_if);
    uvm_config_db#(virtual Decoder_SBTX_pe_if#(NC))::set(
        null, "uvm_test_top", "DECODER_SBTX_PE_VIF", dut.Decoder_U0.u_dec_pe_if);
    uvm_config_db#(virtual Decoder_SBTX_demux_if#(NC))::set(
        null, "uvm_test_top", "DECODER_SBTX_DEMUX_VIF", dut.u_dec_demux_if);
    uvm_config_db#(virtual pe_sbtx_out_if#(DATA_WIDTH))::set(
        null, "uvm_test_top", "PE_SBTX_FIFO_VIF", dut.Priority_Encoder_U0.u_pe_out_if);
    uvm_config_db#(virtual fsm_sbtx_if)::set(
        null, "uvm_test_top", "FSM_SBTX_VIF", dut.TX_FSM_U0.u_fsm_if);

    run_test();
  end
endmodule
