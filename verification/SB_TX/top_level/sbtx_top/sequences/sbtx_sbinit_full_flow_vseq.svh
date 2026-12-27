`ifndef SBTX_SBINIT_FULL_FLOW_VSEQ_SVH
`define SBTX_SBINIT_FULL_FLOW_VSEQ_SVH

// =============================================================================
// Virtual Sequence: sbtx_sbinit_full_flow_vseq
// =============================================================================
// Composes the reusable LEGO-block sequences for FLOW-01:
//   - 1.1: RESET silence (Send_Pattern=1 while State==RESET) -> SBINIT start
//   - 1.2: Randomized pre-detection bursts [1:6] -> 4x 96-UI tail + done pulses
//   - 1.3: SBINIT_out_of_Reset repeat loop [2:6] frames (Ser_Done stays 0)
//   - 1.4: Send_Pattern drop (stay in SBINIT) -> SBINIT_done -> Ser_Done=1
//   - 1.9: Exit SBINIT (>=3 SBCLK) -> re-enter SBINIT -> full bring-up repeats
// =============================================================================
class sbtx_sbinit_full_flow_vseq extends sbtx_top_vseq;
  `uvm_object_utils(sbtx_sbinit_full_flow_vseq)

  localparam logic [DATA_WIDTH-1:0] SBINIT_DONE_WORD = 64'h0000_0100_0024_4012;
  localparam int unsigned           LCLK_PER_FRAME   = 240; // 96 SBCLK * (10ns/4ns)

  // Randomized scenario parameters (can also be overridden via constraints/config)
  rand int unsigned pre_sbinit_idle_lclk;
  rand int unsigned pre_det_bursts_1;
  rand int unsigned pre_det_bursts_2;
  rand int unsigned oor_repeat_frames;
  rand LTSM_state_e reentry_exit_state;
  rand int unsigned reentry_hold_lclk;

  constraint c_full_flow {
    soft pre_sbinit_idle_lclk inside {[0:10]};
    soft pre_det_bursts_1     inside {[1:6]};
    soft pre_det_bursts_2     inside {[1:3]};
    soft oor_repeat_frames    inside {[2:6]};
    soft reentry_exit_state   inside {MBINIT, ACTIVE, RESET};
    soft reentry_hold_lclk    inside {[12:30]}; // >= 3 SBCLK for Gray_Synchronizer
  }

  function new(string name = "sbtx_sbinit_full_flow_vseq");
    super.new(name);
  endfunction

  // Helper: run one complete SBINIT bring-up using ctrl + sbrx LEGO blocks
  virtual task run_sbinit_bringup(int unsigned pre_det_bursts, string tag);
    sbtx_ctrl_hold_seq       ctrl_enter;
    sbtx_ctrl_wait_event_seq ctrl_wait_done;
    sbtx_sbrx_detect_seq     sbrx_det;
    int unsigned             pre_wait_sbclk;
    int unsigned             sbrx_timeout;
    int unsigned             ctrl_timeout;

    pre_wait_sbclk = pre_det_bursts * 96;
    sbrx_timeout   = (pre_wait_sbclk + 96 + 384) * 2 + 200;
    ctrl_timeout   = (sbrx_timeout * 3) + 500;

    ctrl_enter = sbtx_ctrl_hold_seq::type_id::create({tag, "_ctrl_enter"});
    ctrl_enter.state        = SBINIT;
    ctrl_enter.send_pattern = 1'b1;
    ctrl_enter.cycles       = 6;

    ctrl_wait_done = sbtx_ctrl_wait_event_seq::type_id::create({tag, "_ctrl_wait_done"});
    ctrl_wait_done.state          = SBINIT;
    ctrl_wait_done.send_pattern   = 1'b1;
    ctrl_wait_done.wait_event     = sbtx_ctrl_wait_event_seq::WAIT_PAT_DONE_SYNCH;
    ctrl_wait_done.timeout_cycles = ctrl_timeout;

    sbrx_det = sbtx_sbrx_detect_seq::type_id::create({tag, "_sbrx_det"});
    sbrx_det.pre_wait_sbclk    = pre_wait_sbclk;
    sbrx_det.pulse_sbclk       = 3;
    sbrx_det.wait_for_pat_done = 1'b1;
    sbrx_det.timeout_cycles    = sbrx_timeout;

    fork
      begin
        ctrl_enter.start(p_sequencer.ctrl_seqr);
        ctrl_wait_done.start(p_sequencer.ctrl_seqr);
      end
      sbrx_det.start(p_sequencer.sbrx_sbinit_seqr);
    join
  endtask

  virtual task body();
    sbtx_ctrl_reset_seq      ctrl_rst;
    sbtx_ctrl_hold_seq       ctrl_hold;
    sbtx_ctrl_wait_event_seq ctrl_wait_ser;
    sbtx_sbrx_reset_seq      sbrx_rst;
    sbtx_phy_idle_seq        phy_idle;
    sbtx_phy_send_msg_seq    phy_msg;
    sbtx_top_d2d_cfg_seq     d2d_idle;
    sbtx_top_vseq_cfg        dummy_cfg;

    if (!this.randomize())
      `uvm_fatal("SBINIT_FULL", "Failed to randomize sbtx_sbinit_full_flow_vseq")

    `uvm_info("SBINIT_FULL",
      $sformatf("Params: pre_idle=%0d bursts1=%0d oor_frames=%0d exit_state=%s exit_hold=%0d bursts2=%0d",
        pre_sbinit_idle_lclk, pre_det_bursts_1, oor_repeat_frames,
        reentry_exit_state.name(), reentry_hold_lclk, pre_det_bursts_2),
      UVM_LOW)

    // Phase 1 [1.1]: Reset & RESET Silence (Send_Pattern=1 while State==RESET)
    `uvm_info("SBINIT_FULL", "Step 1 [1.1]: Reset & RESET silence check", UVM_LOW)
    ctrl_rst = sbtx_ctrl_reset_seq::type_id::create("ctrl_rst");
    ctrl_rst.rst_cycles          = 5;
    ctrl_rst.post_rst_cycles     = 4 + pre_sbinit_idle_lclk;
    ctrl_rst.send_pat_during_rst = 1'b1;
    ctrl_rst.send_pat_after_rst  = 1'b1;

    sbrx_rst = sbtx_sbrx_reset_seq::type_id::create("sbrx_rst");
    sbrx_rst.rst_cycles      = 3;
    sbrx_rst.post_rst_cycles = 2;

    phy_idle = sbtx_phy_idle_seq::type_id::create("phy_idle");
    phy_idle.cycles = 10;

    dummy_cfg = sbtx_top_vseq_cfg::type_id::create("dummy_cfg");
    d2d_idle  = sbtx_top_d2d_cfg_seq::type_id::create("d2d_idle");
    d2d_idle.cfg              = dummy_cfg;
    d2d_idle.phase_mode       = sbtx_top_d2d_cfg_seq::D2D_PHASE_IDLE_INIT;
    d2d_idle.init_idle_cycles = 10;

    fork
      ctrl_rst.start(p_sequencer.ctrl_seqr);
      sbrx_rst.start(p_sequencer.sbrx_sbinit_seqr);
      phy_idle.start(p_sequencer.pe_phy_seqr);
      d2d_idle.start(p_sequencer.wr_control_seqr);
    join

    // Phase 2 [1.2]: 1st SBINIT Bring-Up (randomized [1:6] pre-detect bursts)
    `uvm_info("SBINIT_FULL", "Step 2 [1.2]: 1st SBINIT bring-up -> Pattern_Done / Synch", UVM_LOW)
    run_sbinit_bringup(pre_det_bursts_1, "sbinit_1");

    // Phase 3 [1.3]: SBINIT_out_of_Reset Repeat Loop (Ser_Done stays 0)
    `uvm_info("SBINIT_FULL", "Step 3 [1.3]: Holding SBINIT + Send_Pattern=1 for OOR loop", UVM_LOW)
    ctrl_hold = sbtx_ctrl_hold_seq::type_id::create("ctrl_oor_hold");
    ctrl_hold.state        = SBINIT;
    ctrl_hold.send_pattern = 1'b1;
    ctrl_hold.cycles       = oor_repeat_frames * LCLK_PER_FRAME;
    ctrl_hold.start(p_sequencer.ctrl_seqr);

    // Phase 4 [1.4]: Drop Send_Pattern=0 (stay in SBINIT) + send SBINIT_done -> Ser_Done
    `uvm_info("SBINIT_FULL", "Step 4 [1.4]: Dropping Send_Pattern=0 & sending SBINIT_done", UVM_LOW)
    phy_msg = sbtx_phy_send_msg_seq::type_id::create("phy_sbinit_done");
    phy_msg.is_2p      = 1'b0;
    phy_msg.hdr_word   = SBINIT_DONE_WORD;
    phy_msg.idle_after = 5;

    ctrl_wait_ser = sbtx_ctrl_wait_event_seq::type_id::create("ctrl_wait_ser");
    ctrl_wait_ser.state          = SBINIT;
    ctrl_wait_ser.send_pattern   = 1'b0;
    ctrl_wait_ser.wait_event     = sbtx_ctrl_wait_event_seq::WAIT_SER_DONE;
    ctrl_wait_ser.timeout_cycles = 2000;

    fork
      ctrl_wait_ser.start(p_sequencer.ctrl_seqr);
      phy_msg.start(p_sequencer.pe_phy_seqr);
    join

    // Phase 5 [1.9]: Exit SBINIT (>=3 SBCLK) -> Re-enter SBINIT -> Repeat Bring-Up
    `uvm_info("SBINIT_FULL",
      $sformatf("Step 5 [1.9]: Exit SBINIT -> %s (%0d LCLK) -> re-enter SBINIT",
        reentry_exit_state.name(), reentry_hold_lclk),
      UVM_LOW)
    ctrl_hold = sbtx_ctrl_hold_seq::type_id::create("ctrl_exit_hold");
    ctrl_hold.state        = reentry_exit_state;
    ctrl_hold.send_pattern = 1'b0;
    ctrl_hold.cycles       = reentry_hold_lclk;
    ctrl_hold.start(p_sequencer.ctrl_seqr);

    run_sbinit_bringup(pre_det_bursts_2, "sbinit_2");

    // Settle in ACTIVE after 2nd bring-up
    ctrl_hold = sbtx_ctrl_hold_seq::type_id::create("ctrl_finish_active");
    ctrl_hold.state        = ACTIVE;
    ctrl_hold.send_pattern = 1'b0;
    ctrl_hold.cycles       = 10;
    ctrl_hold.start(p_sequencer.ctrl_seqr);

    `uvm_info("SBINIT_FULL", "sbtx_sbinit_full_flow_vseq completed.", UVM_LOW)
  endtask
endclass

`endif // SBTX_SBINIT_FULL_FLOW_VSEQ_SVH
