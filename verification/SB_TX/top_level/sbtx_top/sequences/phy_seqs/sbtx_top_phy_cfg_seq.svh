`ifndef SBTX_TOP_PHY_CFG_SEQ_SVH
`define SBTX_TOP_PHY_CFG_SEQ_SVH

// =============================================================================
// Configurable Controller / PHY Traffic Sequence (runs on pe_phy_seqr)
// =============================================================================
class sbtx_top_phy_cfg_seq extends pe_sbtx_PHY_base_seq;
  `uvm_object_utils(sbtx_top_phy_cfg_seq)

  typedef enum {
    PHY_PHASE_IDLE_INIT,
    PHY_PHASE_TRAFFIC
  } phy_phase_e;

  sbtx_top_vseq_cfg cfg;
  phy_phase_e       phase_mode       = PHY_PHASE_TRAFFIC;
  int unsigned      init_idle_cycles = 10;

  function new(string name = "sbtx_top_phy_cfg_seq");
    super.new(name);
  endfunction

  virtual task body();
    if (cfg == null) begin
      if (!uvm_config_db#(sbtx_top_vseq_cfg)::get(m_sequencer, "", "vseq_cfg", cfg))
        `uvm_fatal("PHY_CFG_SEQ", "sbtx_top_vseq_cfg not set (neither handle nor config_db)")
    end

    if (phase_mode == PHY_PHASE_IDLE_INIT) begin
      drive_phy_idle(init_idle_cycles);
      return;
    end

    if (!cfg.phy_enable || cfg.phy_num_msgs == 0)
      return;

    `uvm_info("PHY_CFG_SEQ",
      $sformatf("Sending %0d configured PHY messages (two_phase=%0d%%)",
        cfg.phy_num_msgs, cfg.phy_two_phase_pct),
      UVM_LOW)

    for (int unsigned i = 0; i < cfg.phy_num_msgs; i++) begin
      bit                    is_2p;
      logic [DATA_WIDTH-1:0] hdr_word;
      logic [DATA_WIDTH-1:0] data_word;
      int unsigned           gap_cycles;

      if (!std::randomize(is_2p, hdr_word, data_word, gap_cycles) with {
        if (local::cfg.phy_two_phase_pct == 0)
          is_2p == 1'b0;
        else if (local::cfg.phy_two_phase_pct >= 100)
          is_2p == 1'b1;
        else
          is_2p dist {1'b1 := local::cfg.phy_two_phase_pct, 1'b0 := (100 - local::cfg.phy_two_phase_pct)};
        gap_cycles inside {[local::cfg.phy_min_gap_cycles : local::cfg.phy_max_gap_cycles]};
      }) begin
        `uvm_fatal("PHY_CFG_SEQ", "std::randomize failed")
      end

      if (!is_2p) begin
        // 1-phase PHY message (1-cycle Priority_Encoder grant hold)
        drive_phy_item(.rst_n(1'b1), .en(1'b1), .data_marker(1'b0), .data(hdr_word), .rand_data(1'b0));
        drive_phy_item(.rst_n(1'b1), .en(1'b0), .data_marker(1'b0), .data(hdr_word), .rand_data(1'b0));
      end
      else begin
        // 2-phase PHY message (header + data)
        drive_phy_item(.rst_n(1'b1), .en(1'b1), .data_marker(1'b1), .data(hdr_word),  .rand_data(1'b0));
        drive_phy_item(.rst_n(1'b1), .en(1'b1), .data_marker(1'b0), .data(data_word), .rand_data(1'b0));
        drive_phy_item(.rst_n(1'b1), .en(1'b0), .data_marker(1'b0), .data(data_word), .rand_data(1'b0));
      end

      if (gap_cycles > 0)
        drive_phy_idle(gap_cycles);
    end

    drive_phy_idle(5);
  endtask
endclass

`endif // SBTX_TOP_PHY_CFG_SEQ_SVH
