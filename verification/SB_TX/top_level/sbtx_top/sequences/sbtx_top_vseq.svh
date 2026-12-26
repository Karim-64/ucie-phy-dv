`ifndef SBTX_TOP_VSEQ_SVH
`define SBTX_TOP_VSEQ_SVH

// =============================================================================
// sbtx_top_vseq — Configurable Top-Level Virtual Sequence
// =============================================================================
// Fetches sbtx_top_vseq_cfg from uvm_config_db (set by the test in build_phase)
// and orchestrates the reusable configurable agent sequences:
//   Phase 1: Reset & bus idle initialization
//   Phase 2: SBINIT link training bring-up -> configured LTSM state
//   Phase 3: Configured traffic streams (D2D and/or PHY) in parallel
// =============================================================================
class sbtx_top_vseq extends uvm_sequence#(uvm_sequence_item);
  `uvm_object_utils(sbtx_top_vseq)
  `uvm_declare_p_sequencer(sbtx_top_vseqr)

  sbtx_top_vseq_cfg cfg;

  function new(string name = "sbtx_top_vseq");
    super.new(name);
  endfunction

  virtual task body();
    sbtx_top_ctrl_cfg_seq ctrl_rst_seq;
    sbtx_top_sbrx_cfg_seq sbrx_rst_seq;
    sbtx_top_d2d_cfg_seq  d2d_idle_seq;
    sbtx_top_phy_cfg_seq  phy_idle_seq;

    // Pull scenario configuration from uvm_config_db using m_sequencer context
    if (cfg == null) begin
      if (!uvm_config_db#(sbtx_top_vseq_cfg)::get(m_sequencer, "", "vseq_cfg", cfg))
        `uvm_fatal("SBTX_TOP_VSEQ", "sbtx_top_vseq_cfg not found in uvm_config_db for vseqr")
    end

    `uvm_info("SBTX_TOP_VSEQ", {"Running scenario: ", cfg.convert2string()}, UVM_LOW)

    // -------------------------------------------------------------------------
    // Phase 1: Reset & bus idle initialization across active agents
    // -------------------------------------------------------------------------
    ctrl_rst_seq = sbtx_top_ctrl_cfg_seq::type_id::create("ctrl_rst_seq");
    ctrl_rst_seq.cfg        = cfg;
    ctrl_rst_seq.phase_mode = sbtx_top_ctrl_cfg_seq::CTRL_PHASE_RESET;

    sbrx_rst_seq = sbtx_top_sbrx_cfg_seq::type_id::create("sbrx_rst_seq");
    sbrx_rst_seq.cfg        = cfg;
    sbrx_rst_seq.phase_mode = sbtx_top_sbrx_cfg_seq::SBRX_PHASE_RESET;

    d2d_idle_seq = sbtx_top_d2d_cfg_seq::type_id::create("d2d_idle_seq");
    d2d_idle_seq.cfg        = cfg;
    d2d_idle_seq.phase_mode = sbtx_top_d2d_cfg_seq::D2D_PHASE_IDLE_INIT;

    phy_idle_seq = sbtx_top_phy_cfg_seq::type_id::create("phy_idle_seq");
    phy_idle_seq.cfg        = cfg;
    phy_idle_seq.phase_mode = sbtx_top_phy_cfg_seq::PHY_PHASE_IDLE_INIT;

    `uvm_info("SBTX_TOP_VSEQ", "Phase 1: Reset and bus initialization", UVM_LOW)
    fork
      if (p_sequencer.ctrl_seqr        != null) ctrl_rst_seq.start(p_sequencer.ctrl_seqr);
      if (p_sequencer.sbrx_sbinit_seqr != null) sbrx_rst_seq.start(p_sequencer.sbrx_sbinit_seqr);
      if (p_sequencer.wr_control_seqr  != null) d2d_idle_seq.start(p_sequencer.wr_control_seqr);
      if (p_sequencer.pe_phy_seqr      != null) phy_idle_seq.start(p_sequencer.pe_phy_seqr);
    join

    // -------------------------------------------------------------------------
    // Phase 2: SBINIT bring-up -> cfg.post_sbinit_state
    // -------------------------------------------------------------------------
    if (cfg.do_sbinit) begin
      sbtx_top_ctrl_cfg_seq ctrl_sbinit_seq;
      sbtx_top_sbrx_cfg_seq sbrx_sbinit_seq;

      ctrl_sbinit_seq = sbtx_top_ctrl_cfg_seq::type_id::create("ctrl_sbinit_seq");
      ctrl_sbinit_seq.cfg        = cfg;
      ctrl_sbinit_seq.phase_mode = sbtx_top_ctrl_cfg_seq::CTRL_PHASE_SBINIT_BRINGUP;

      sbrx_sbinit_seq = sbtx_top_sbrx_cfg_seq::type_id::create("sbrx_sbinit_seq");
      sbrx_sbinit_seq.cfg        = cfg;
      sbrx_sbinit_seq.phase_mode = sbtx_top_sbrx_cfg_seq::SBRX_PHASE_SBINIT_BRINGUP;

      `uvm_info("SBTX_TOP_VSEQ",
        $sformatf("Phase 2: SBINIT bring-up -> %s", cfg.post_sbinit_state.name()), UVM_LOW)
      fork
        if (p_sequencer.ctrl_seqr        != null) ctrl_sbinit_seq.start(p_sequencer.ctrl_seqr);
        if (p_sequencer.sbrx_sbinit_seqr != null) sbrx_sbinit_seq.start(p_sequencer.sbrx_sbinit_seqr);
      join
    end

    // -------------------------------------------------------------------------
    // Phase 3: Enabled traffic streams (D2D and/or PHY)
    // -------------------------------------------------------------------------
    if (cfg.d2d_enable || cfg.phy_enable) begin
      sbtx_top_d2d_cfg_seq d2d_seq;
      sbtx_top_phy_cfg_seq phy_seq;

      `uvm_info("SBTX_TOP_VSEQ", "Phase 3: Starting configured traffic streams", UVM_LOW)
      fork
        begin
          if (cfg.d2d_enable && p_sequencer.wr_control_seqr != null) begin
            d2d_seq = sbtx_top_d2d_cfg_seq::type_id::create("d2d_seq");
            d2d_seq.cfg        = cfg;
            d2d_seq.phase_mode = sbtx_top_d2d_cfg_seq::D2D_PHASE_TRAFFIC;
            d2d_seq.start(p_sequencer.wr_control_seqr);
          end
        end
        begin
          if (cfg.phy_enable && p_sequencer.pe_phy_seqr != null) begin
            phy_seq = sbtx_top_phy_cfg_seq::type_id::create("phy_seq");
            phy_seq.cfg        = cfg;
            phy_seq.phase_mode = sbtx_top_phy_cfg_seq::PHY_PHASE_TRAFFIC;
            phy_seq.start(p_sequencer.pe_phy_seqr);
          end
        end
      join
    end

    `uvm_info("SBTX_TOP_VSEQ", "All configured scenario phases completed.", UVM_LOW)
  endtask
endclass

`endif // SBTX_TOP_VSEQ_SVH
