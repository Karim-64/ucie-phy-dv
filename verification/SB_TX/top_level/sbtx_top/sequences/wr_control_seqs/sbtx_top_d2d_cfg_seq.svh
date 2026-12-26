`ifndef SBTX_TOP_D2D_CFG_SEQ_SVH
`define SBTX_TOP_D2D_CFG_SEQ_SVH

// =============================================================================
// Configurable D2D / RDI Traffic Sequence (runs on wr_control_seqr)
// =============================================================================
// Uses sbtx_top_vseq_cfg knobs to constrain wr_control_sbtx_sequence_item
// dynamically (opcode classes, local/remote RARs, idle gaps, parity errors).
// =============================================================================
class sbtx_top_d2d_cfg_seq extends wr_control_sbtx_base_sequence;
  `uvm_object_utils(sbtx_top_d2d_cfg_seq)

  typedef enum {
    D2D_PHASE_IDLE_INIT,
    D2D_PHASE_TRAFFIC
  } d2d_phase_e;

  sbtx_top_vseq_cfg cfg;
  d2d_phase_e       phase_mode       = D2D_PHASE_TRAFFIC;
  int unsigned      init_idle_cycles = 10;

  function new(string name = "sbtx_top_d2d_cfg_seq");
    super.new(name);
  endfunction

  virtual task body();
    if (cfg == null) begin
      if (!uvm_config_db#(sbtx_top_vseq_cfg)::get(m_sequencer, "", "vseq_cfg", cfg))
        `uvm_fatal("D2D_CFG_SEQ", "sbtx_top_vseq_cfg not set (neither handle nor config_db)")
    end

    if (phase_mode == D2D_PHASE_IDLE_INIT) begin
      repeat (init_idle_cycles)
        drive_cycle(1'b1, 1'b0, 32'h0000_0000);
      return;
    end

    if (!cfg.d2d_enable || cfg.d2d_num_pkts == 0)
      return;

    `uvm_info("D2D_CFG_SEQ",
      $sformatf("Sending %0d configured D2D packets (idle=[%0d:%0d], cp_err=%0d%%, dp_err=%0d%%)",
        cfg.d2d_num_pkts, cfg.d2d_min_idle_cycles, cfg.d2d_max_idle_cycles,
        cfg.d2d_cp_err_pct, cfg.d2d_dp_err_pct),
      UVM_LOW)

    begin
      bit last_was_comp = 1'b0;

      for (int unsigned i = 0; i < cfg.d2d_num_pkts; i++) begin
        wr_control_sbtx_sequence_item#(NC) pkt;
        bit allow_any_rar;
        bit allow_comp_now;
        bit allow_req_resp_now;

        allow_any_rar      = cfg.d2d_allow_local_rar || cfg.d2d_allow_remote_rar;
        // Respect FIFO_SBTX protocol limits (<=1 completion and <=2 req/resp in Sync FIFO)
        allow_comp_now     = cfg.d2d_allow_comp && !fifo_status.compl_in_fifo && !last_was_comp;
        allow_req_resp_now = (fifo_status.req_resp_in_fifo < 2);

        pkt = wr_control_sbtx_sequence_item#(NC)::type_id::create($sformatf("d2d_pkt_%0d", i));

        if (!pkt.randomize() with {
          // 1. Legal vs illegal opcode mode
          use_raw_opcode == local::cfg.d2d_allow_illegal_op;

          // 2. Packet class gating (for legal opcodes)
          if (!use_raw_opcode) {
            if (!local::allow_any_rar)      !(opcode inside {rar_packets});
            if (!local::cfg.d2d_allow_msg)  !(opcode inside {msg_packets});
            if (!local::allow_comp_now)     !(opcode inside {comp_packets});
            if (!local::allow_req_resp_now && (opcode == SB_MSG_NO_DATA))
              !(msgcode inside {req_resp_msgcodes});
          }

          // 3. Local vs Remote RAR gating via dstid[2]
          if (!use_raw_opcode && (opcode inside {rar_packets})) {
            if (local::cfg.d2d_allow_local_rar && !local::cfg.d2d_allow_remote_rar)
              dstid[2] == 1'b0;
            else if (!local::cfg.d2d_allow_local_rar && local::cfg.d2d_allow_remote_rar)
              dstid[2] == 1'b1;
          }

          // 4. Inter-packet idle gap bounds
          num_idle_cycles inside {[local::cfg.d2d_min_idle_cycles : local::cfg.d2d_max_idle_cycles]};

          // 5. Parity error injection percentages
          if (local::cfg.d2d_cp_err_pct == 0)
            inject_cp_err == 1'b0;
          else if (local::cfg.d2d_cp_err_pct >= 100)
            inject_cp_err == 1'b1;
          else
            inject_cp_err dist {1'b1 := local::cfg.d2d_cp_err_pct, 1'b0 := (100 - local::cfg.d2d_cp_err_pct)};

          if (local::cfg.d2d_dp_err_pct == 0)
            inject_dp_err == 1'b0;
          else if (local::cfg.d2d_dp_err_pct >= 100)
            inject_dp_err == 1'b1;
          else
            inject_dp_err dist {1'b1 := local::cfg.d2d_dp_err_pct, 1'b0 := (100 - local::cfg.d2d_dp_err_pct)};
        }) begin
          `uvm_fatal("D2D_CFG_SEQ", $sformatf("Randomization failed for packet %0d", i))
        end

        send_packet(pkt);
        last_was_comp = (!pkt.use_raw_opcode && (pkt.opcode inside {comp_packets}));
      end
    end

    drain_pipeline(cfg.d2d_drain_lclk_cycles);
  endtask
endclass

`endif // SBTX_TOP_D2D_CFG_SEQ_SVH
