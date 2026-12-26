`ifndef SBTX_TOP_SANITY_VSEQ_SVH
`define SBTX_TOP_SANITY_VSEQ_SVH

// ---------------------------------------------------------------------------
// Helper sub-sequences for sbtx_top_sanity_vseq
// ---------------------------------------------------------------------------

class sbtx_sanity_ctrl_rst_seq extends sbtx_top_ctrl_base_seq;
  `uvm_object_utils(sbtx_sanity_ctrl_rst_seq)

  function new(string name = "sbtx_sanity_ctrl_rst_seq");
    super.new(name);
  endfunction

  task body();
    repeat (5) drive_ctrl_item(.RST_n(1'b0), .State(RESET), .Send_Pattern(1'b0), .Progress_Stop(1'b0));
    repeat (4) drive_ctrl_item(.RST_n(1'b1), .State(RESET), .Send_Pattern(1'b0), .Progress_Stop(1'b0));
  endtask
endclass

class sbtx_sanity_ctrl_sbinit_seq extends sbtx_top_ctrl_base_seq;
  `uvm_object_utils(sbtx_sanity_ctrl_sbinit_seq)

  function new(string name = "sbtx_sanity_ctrl_sbinit_seq");
    super.new(name);
  endfunction

  task body();
    sbtx_top_ctrl_sequence_item mon_item;
    bit done_seen = 1'b0;
    int wait_cnt  = 0;

    // Enter SBINIT with Send_Pattern asserted
    repeat (6) drive_ctrl_item(.RST_n(1'b1), .State(SBINIT), .Send_Pattern(1'b1), .Progress_Stop(1'b0));

    // Hold SBINIT + Send_Pattern until Pattern_Done_Synch pulses
    while (!done_seen && wait_cnt < 5000) begin
      drive_ctrl_item(.RST_n(1'b1), .State(SBINIT), .Send_Pattern(1'b1), .Progress_Stop(1'b0));
      while (p_sequencer.seqr_fifo.try_get(mon_item)) begin
        if (mon_item.Pattern_Done_Synch === 1'b1)
          done_seen = 1'b1;
      end
      wait_cnt++;
    end

    if (!done_seen)
      `uvm_error("SANITY_CTRL_SEQ", "Timed out waiting for Pattern_Done_Synch == 1")
    else
      `uvm_info("SANITY_CTRL_SEQ", $sformatf("Observed Pattern_Done_Synch after %0d LCLK cycles", wait_cnt), UVM_LOW)

    // Transition to ACTIVE and hold for CDC synchronization
    repeat (10) drive_ctrl_item(.RST_n(1'b1), .State(ACTIVE), .Send_Pattern(1'b0), .Progress_Stop(1'b0));
  endtask
endclass

class sbtx_sanity_sbrx_rst_seq extends sbtx_top_sbrx_sbinit_base_seq;
  `uvm_object_utils(sbtx_sanity_sbrx_rst_seq)

  function new(string name = "sbtx_sanity_sbrx_rst_seq");
    super.new(name);
  endfunction

  task body();
    repeat (3) drive_sbrx_sbinit_item(.SB_RST_n(1'b0), .Pattern_Detected(1'b0));
    repeat (2) drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b0));
  endtask
endclass

class sbtx_sanity_sbrx_sbinit_seq extends sbtx_top_sbrx_sbinit_base_seq;
  `uvm_object_utils(sbtx_sanity_sbrx_sbinit_seq)

  function new(string name = "sbtx_sanity_sbrx_sbinit_seq");
    super.new(name);
  endfunction

  task body();
    sbtx_top_sbrx_sbinit_sequence_item mon_item;
    bit done_seen = 1'b0;
    int wait_cnt  = 0;

    // Wait briefly, then pulse Pattern_Detected for fast bring-up
    repeat (3) drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b0));
    repeat (3) drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b1));

    // Deassert Pattern_Detected and wait for Pattern_Done
    while (!done_seen && wait_cnt < 2000) begin
      drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b0));
      while (p_sequencer.seqr_fifo.try_get(mon_item)) begin
        if (mon_item.Pattern_Done === 1'b1)
          done_seen = 1'b1;
      end
      wait_cnt++;
    end

    if (!done_seen)
      `uvm_error("SANITY_SBRX_SEQ", "Timed out waiting for Pattern_Done == 1")
    else
      `uvm_info("SANITY_SBRX_SEQ", $sformatf("Observed Pattern_Done after %0d SBCLK cycles", wait_cnt), UVM_LOW)
  endtask
endclass

class sbtx_sanity_wr_ctrl_idle_seq extends wr_control_sbtx_base_sequence;
  `uvm_object_utils(sbtx_sanity_wr_ctrl_idle_seq)

  function new(string name = "sbtx_sanity_wr_ctrl_idle_seq");
    super.new(name);
  endfunction

  task body();
    repeat (10) drive_cycle(1'b1, 1'b0, 32'h0000_0000);
  endtask
endclass

class sbtx_sanity_wr_ctrl_pkt_seq extends wr_control_sbtx_base_sequence;
  `uvm_object_utils(sbtx_sanity_wr_ctrl_pkt_seq)

  function new(string name = "sbtx_sanity_wr_ctrl_pkt_seq");
    super.new(name);
  endfunction

  task body();
    send_sideband_packet(SB_MSG_NO_DATA, SB_REQ_TESTS, 1'b0);
    drain_pipeline(5);
  endtask
endclass

class sbtx_sanity_phy_idle_seq extends pe_sbtx_PHY_base_seq;
  `uvm_object_utils(sbtx_sanity_phy_idle_seq)

  function new(string name = "sbtx_sanity_phy_idle_seq");
    super.new(name);
  endfunction

  task body();
    drive_phy_idle(10);
  endtask
endclass

class sbtx_sanity_phy_pkt_seq extends pe_sbtx_PHY_base_seq;
  `uvm_object_utils(sbtx_sanity_phy_pkt_seq)

  function new(string name = "sbtx_sanity_phy_pkt_seq");
    super.new(name);
  endfunction

  task body();
    // Cycle N: assert en=1 so Priority_Encoder_SBTX latches Last_Priority <= PHY_ONLY.
    // Cycle N+1: hold data valid while en=0 because Priority_Encoder_SBTX muxes PHY_Data
    // combinationally on the granted cycle (1-cycle grant latency).
    drive_phy_item(.rst_n(1'b1), .en(1'b1), .data_marker(1'b0), .data(64'hCAFE_BABE_1234_5678), .rand_data(1'b0));
    drive_phy_item(.rst_n(1'b1), .en(1'b0), .data_marker(1'b0), .data(64'hCAFE_BABE_1234_5678), .rand_data(1'b0));
    drive_phy_idle(5);
  endtask
endclass

class sbtx_sanity_uirb_init_seq extends Decoder_SBTX_uirb_base_seq;
  `uvm_object_utils(sbtx_sanity_uirb_init_seq)

  function new(string name = "sbtx_sanity_uirb_init_seq");
    super.new(name);
  endfunction

  task body();
    drive_uirb_idle(.cycles(2), .wait_mon(1'b0));
  endtask
endclass

// ---------------------------------------------------------------------------
// Top-level sanity virtual sequence:
//   1. Reset & idle initialization across all active agents
//   2. Fast SBINIT bring-up with early Pattern_Detected -> ACTIVE
//   3. One 64-bit packet through Priority Encoder (PHY)
//   4. One 64-bit packet through D2D (WR_Control)
// ---------------------------------------------------------------------------
class sbtx_top_sanity_vseq extends uvm_sequence#(uvm_sequence_item);
  `uvm_object_utils(sbtx_top_sanity_vseq)
  `uvm_declare_p_sequencer(sbtx_top_vseqr)

  sbtx_sanity_ctrl_rst_seq     ctrl_rst_seq;
  sbtx_sanity_ctrl_sbinit_seq  ctrl_sbinit_seq;
  sbtx_sanity_sbrx_rst_seq     sbrx_rst_seq;
  sbtx_sanity_sbrx_sbinit_seq  sbrx_sbinit_seq;
  sbtx_sanity_wr_ctrl_idle_seq wr_ctrl_idle_seq;
  sbtx_sanity_wr_ctrl_pkt_seq  wr_ctrl_pkt_seq;
  sbtx_sanity_phy_idle_seq     phy_idle_seq;
  sbtx_sanity_phy_pkt_seq      phy_pkt_seq;
  sbtx_sanity_uirb_init_seq    uirb_init_seq;

  function new(string name = "sbtx_top_sanity_vseq");
    super.new(name);
  endfunction

  task body();
    ctrl_rst_seq     = sbtx_sanity_ctrl_rst_seq::type_id::create("ctrl_rst_seq");
    ctrl_sbinit_seq  = sbtx_sanity_ctrl_sbinit_seq::type_id::create("ctrl_sbinit_seq");
    sbrx_rst_seq     = sbtx_sanity_sbrx_rst_seq::type_id::create("sbrx_rst_seq");
    sbrx_sbinit_seq  = sbtx_sanity_sbrx_sbinit_seq::type_id::create("sbrx_sbinit_seq");
    wr_ctrl_idle_seq = sbtx_sanity_wr_ctrl_idle_seq::type_id::create("wr_ctrl_idle_seq");
    wr_ctrl_pkt_seq  = sbtx_sanity_wr_ctrl_pkt_seq::type_id::create("wr_ctrl_pkt_seq");
    phy_idle_seq     = sbtx_sanity_phy_idle_seq::type_id::create("phy_idle_seq");
    phy_pkt_seq      = sbtx_sanity_phy_pkt_seq::type_id::create("phy_pkt_seq");
    uirb_init_seq    = sbtx_sanity_uirb_init_seq::type_id::create("uirb_init_seq");

    // Phase 1: Reset & bus initialization
    `uvm_info("SBTX_SANITY_VSEQ", "Phase 1: Reset and bus initialization", UVM_LOW)
    fork
      if (p_sequencer.ctrl_seqr         != null) ctrl_rst_seq.start(p_sequencer.ctrl_seqr);
      if (p_sequencer.sbrx_sbinit_seqr  != null) sbrx_rst_seq.start(p_sequencer.sbrx_sbinit_seqr);
      if (p_sequencer.wr_control_seqr   != null) wr_ctrl_idle_seq.start(p_sequencer.wr_control_seqr);
      if (p_sequencer.pe_phy_seqr       != null) phy_idle_seq.start(p_sequencer.pe_phy_seqr);
      if (p_sequencer.decoder_uirb_seqr != null) uirb_init_seq.start(p_sequencer.decoder_uirb_seqr);
    join

    // Phase 2: Fast SBINIT bring-up -> ACTIVE
    `uvm_info("SBTX_SANITY_VSEQ", "Phase 2: Fast SBINIT bring-up to ACTIVE", UVM_LOW)
    fork
      if (p_sequencer.ctrl_seqr        != null) ctrl_sbinit_seq.start(p_sequencer.ctrl_seqr);
      if (p_sequencer.sbrx_sbinit_seqr != null) sbrx_sbinit_seq.start(p_sequencer.sbrx_sbinit_seqr);
    join

    // Phase 3: One 64-bit packet through Priority Encoder (PHY)
    `uvm_info("SBTX_SANITY_VSEQ", "Phase 3: Sending 1 packet via Priority Encoder (PHY)", UVM_LOW)
    if (p_sequencer.pe_phy_seqr != null)
      phy_pkt_seq.start(p_sequencer.pe_phy_seqr);

    // Phase 4: One 64-bit packet through D2D (WR_Control)
    `uvm_info("SBTX_SANITY_VSEQ", "Phase 4: Sending 1 packet via D2D (WR_Control)", UVM_LOW)
    if (p_sequencer.wr_control_seqr != null)
      wr_ctrl_pkt_seq.start(p_sequencer.wr_control_seqr);

    `uvm_info("SBTX_SANITY_VSEQ", "Sanity virtual sequence finished stimulus.", UVM_LOW)
  endtask
endclass

`endif // SBTX_TOP_SANITY_VSEQ_SVH
