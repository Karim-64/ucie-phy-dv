`timescale 1ns/1ps

// =============================================================================
// FIFO_SBTX Design & Environment Assertions (directly using FIFO_SBTX_if)
// =============================================================================
module FIFO_SBTX_sva (
  FIFO_SBTX_if vif
);

  // ---------------------------------------------------------------------------
  // 1. Reset & X-Propagation Checks
  // ---------------------------------------------------------------------------

  // Async Reset Behavior
  always_comb begin
    if (vif.rst_n === 1'b0) begin
      a_async_rst: assert final (vif.empty && !vif.rd_ack &&
                                 (vif.data_out == '0) &&
                                 ({vif.data_marker_out, vif.reg_acc_marker_out, vif.reg_acc_data_marker_out, vif.comp_marker_out} == 4'b0000));
      c_async_rst: cover final  (vif.empty && !vif.rd_ack &&
                                 (vif.data_out == '0) &&
                                 ({vif.data_marker_out, vif.reg_acc_marker_out, vif.reg_acc_data_marker_out, vif.comp_marker_out} == 4'b0000));
    end
  end

  // Sync Reset Behavior
  property p_dut_reset;
    @(posedge vif.clk)
    (vif.rst_n === 1'b0) |-> (vif.empty && !vif.rd_ack &&
                              (vif.data_out == '0) &&
                              ({vif.data_marker_out, vif.reg_acc_marker_out, vif.reg_acc_data_marker_out, vif.comp_marker_out} == 4'b0000));
  endproperty
  a_dut_reset: assert property (p_dut_reset);
  c_dut_reset: cover property  (p_dut_reset);

  property p_ctrl_no_x;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    !$isunknown({vif.empty, vif.rd_ack, vif.data_marker_out, vif.reg_acc_marker_out, vif.reg_acc_data_marker_out, vif.comp_marker_out});
  endproperty
  a_ctrl_no_x: assert property (p_ctrl_no_x);
  c_ctrl_no_x: cover property  (p_ctrl_no_x);

  property p_data_out_no_x_on_ack;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    vif.rd_ack |-> !$isunknown(vif.data_out);
  endproperty
  a_data_out_no_x_on_ack: assert property (p_data_out_no_x_on_ack);
  c_data_out_no_x_on_ack: cover property  (p_data_out_no_x_on_ack);

  // ---------------------------------------------------------------------------
  // 2. Read / Acknowledge / Underflow Handshake
  // ---------------------------------------------------------------------------
  property p_valid_rd_gives_ack;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    (vif.rd_en && !vif.empty) |=> vif.rd_ack;
  endproperty
  a_valid_rd_gives_ack: assert property (p_valid_rd_gives_ack);
  c_valid_rd_gives_ack: cover property  (p_valid_rd_gives_ack);

  property p_ack_requires_valid_rd;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    vif.rd_ack |-> $past(vif.rst_n && vif.rd_en && !vif.empty);
  endproperty
  a_ack_requires_valid_rd: assert property (p_ack_requires_valid_rd);
  c_ack_requires_valid_rd: cover property  (p_ack_requires_valid_rd);

  property p_underflow_no_ack;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    (vif.rd_en && vif.empty) |=> !vif.rd_ack;
  endproperty
  a_underflow_no_ack: assert property (p_underflow_no_ack);
  c_underflow_no_ack: cover property  (p_underflow_no_ack);

  // ---------------------------------------------------------------------------
  // 3. Multi-Beat Read Data Atomicity & Output Marker Integrity
  // ---------------------------------------------------------------------------
  // Header read with data_marker_out=1 must be paired on the very next rd_ack with a data beat (all markers 0)
  property p_rd_data_atomicity;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    (vif.rd_ack && vif.data_marker_out) ##1 (!vif.rd_ack[*0:$] ##1 vif.rd_ack) |->
      ({vif.data_marker_out, vif.reg_acc_marker_out, vif.reg_acc_data_marker_out, vif.comp_marker_out} == 4'b0000);
  endproperty
  a_rd_data_atomicity: assert property (p_rd_data_atomicity);
  c_rd_data_atomicity: cover property  (p_rd_data_atomicity);

  property p_out_markers_mutex;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    vif.rd_ack |-> !(vif.comp_marker_out && vif.reg_acc_marker_out);
  endproperty
  a_out_markers_mutex: assert property (p_out_markers_mutex);
  c_out_markers_mutex: cover property  (p_out_markers_mutex);

  property p_out_rar_dm_implies_rar;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    (vif.rd_ack && vif.reg_acc_data_marker_out) |->
      (vif.reg_acc_marker_out && !vif.data_marker_out /*64-rar reads, no data*/ && !vif.comp_marker_out);
  endproperty
  a_out_rar_dm_implies_rar: assert property (p_out_rar_dm_implies_rar);
  c_out_rar_dm_implies_rar: cover property  (p_out_rar_dm_implies_rar);

  property p_out_comp_no_rar;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    (vif.rd_ack && vif.comp_marker_out) |-> (!vif.reg_acc_marker_out && !vif.reg_acc_data_marker_out);
  endproperty
  a_out_comp_no_rar: assert property (p_out_comp_no_rar);
  c_out_comp_no_rar: cover property  (p_out_comp_no_rar);

  // ---------------------------------------------------------------------------
  // 4. Environment / Input Protocol Assertions
  // ---------------------------------------------------------------------------
  property p_env_ctrl_no_x;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    !$isunknown({vif.wr_en, vif.rd_en, vif.data_marker, vif.reg_acc_marker, vif.reg_acc_data_marker, vif.comp_marker, vif.req_resp_marker});
  endproperty
  a_env_ctrl_no_x: assert property (p_env_ctrl_no_x);
  c_env_ctrl_no_x: cover property  (p_env_ctrl_no_x);

  property p_env_wr_markers_mutex;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    vif.wr_en |-> $onehot0({vif.comp_marker, vif.reg_acc_marker, vif.req_resp_marker});
  endproperty
  a_env_wr_markers_mutex: assert property (p_env_wr_markers_mutex);
  c_env_wr_markers_mutex: cover property  (p_env_wr_markers_mutex);

  property p_env_rar_dm_markers;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    (vif.wr_en && vif.reg_acc_data_marker) |-> (vif.reg_acc_marker && !vif.data_marker);
  endproperty
  a_env_rar_dm_markers: assert property (p_env_rar_dm_markers);
  c_env_rar_dm_markers: cover property  (p_env_rar_dm_markers);

  // Currently valid, would be disabled if adapter req_resp msgs with data become supported
  property p_env_req_resp_no_data;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    (vif.wr_en && vif.req_resp_marker) |-> !vif.data_marker;
  endproperty
  a_env_req_resp_no_data: assert property (p_env_req_resp_no_data);
  c_env_req_resp_no_data: cover property  (p_env_req_resp_no_data);

  // Header write with data_marker=1 must be immediately followed by its data payload beat (all markers 0)
  property p_env_data_beat_follows_dm;
    @(posedge vif.clk) disable iff (vif.rst_n !== 1'b1)
    (vif.wr_en && vif.data_marker) |=>
      (vif.wr_en && ({vif.data_marker, vif.reg_acc_marker, vif.reg_acc_data_marker, vif.comp_marker, vif.req_resp_marker} == 5'b00000));
  endproperty
  a_env_data_beat_follows_dm: assert property (p_env_data_beat_follows_dm);
  c_env_data_beat_follows_dm: cover property  (p_env_data_beat_follows_dm);

  // ---------------------------------------------------------------------------
  // 5. Key SVA Cover Directives
  // ---------------------------------------------------------------------------
  c_sim_wr_rd_nonempty: cover property (@(posedge vif.clk) disable iff (vif.rst_n !== 1'b1) (vif.wr_en && vif.rd_en && !vif.empty));
  c_underflow_attempt:  cover property (@(posedge vif.clk) disable iff (vif.rst_n !== 1'b1) (vif.rd_en && vif.empty));
  c_rd_comp_with_data:  cover property (@(posedge vif.clk) disable iff (vif.rst_n !== 1'b1) (vif.rd_ack && vif.comp_marker_out && vif.data_marker_out));
  c_rd_rar_with_data:   cover property (@(posedge vif.clk) disable iff (vif.rst_n !== 1'b1) (vif.rd_ack && vif.reg_acc_marker_out && vif.data_marker_out));
  c_rd_rar_64b_rd:      cover property (@(posedge vif.clk) disable iff (vif.rst_n !== 1'b1) (vif.rd_ack && vif.reg_acc_marker_out && vif.reg_acc_data_marker_out));
  c_mid_traffic_reset:  cover property (@(posedge vif.clk) ((vif.wr_en || vif.rd_en) ##1 !vif.rst_n));

endmodule
