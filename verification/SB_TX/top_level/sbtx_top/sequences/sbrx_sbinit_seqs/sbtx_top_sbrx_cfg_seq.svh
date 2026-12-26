`ifndef SBTX_TOP_SBRX_CFG_SEQ_SVH
`define SBTX_TOP_SBRX_CFG_SEQ_SVH

// =============================================================================
// Configurable SBRX SBINIT Sequence (runs on sbrx_sbinit_seqr)
// =============================================================================
class sbtx_top_sbrx_cfg_seq extends sbtx_top_sbrx_sbinit_base_seq;
  `uvm_object_utils(sbtx_top_sbrx_cfg_seq)

  typedef enum {
    SBRX_PHASE_RESET,
    SBRX_PHASE_SBINIT_BRINGUP
  } sbrx_phase_e;

  sbtx_top_vseq_cfg cfg;
  sbrx_phase_e      phase_mode = SBRX_PHASE_RESET;

  function new(string name = "sbtx_top_sbrx_cfg_seq");
    super.new(name);
  endfunction

  virtual task body();
    if (cfg == null) begin
      if (!uvm_config_db#(sbtx_top_vseq_cfg)::get(m_sequencer, "", "vseq_cfg", cfg))
        `uvm_fatal("SBRX_CFG_SEQ", "sbtx_top_vseq_cfg not set (neither handle nor config_db)")
    end

    case (phase_mode)
      SBRX_PHASE_RESET: begin
        repeat (cfg.reset_sbclk_cycles)
          drive_sbrx_sbinit_item(.SB_RST_n(1'b0), .Pattern_Detected(1'b0));
        repeat (cfg.post_reset_sbclk_cycles)
          drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b0));
      end

      SBRX_PHASE_SBINIT_BRINGUP: begin
        sbtx_top_sbrx_sbinit_sequence_item mon_item;
        bit done_seen = 1'b0;
        int wait_cnt  = 0;

        repeat (cfg.pre_detect_sbclk_cycles)
          drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b0));

        repeat (cfg.detect_pulse_sbclk_cycles)
          drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b1));

        while (!done_seen && wait_cnt < 2000) begin
          drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b0));
          while (p_sequencer.seqr_fifo.try_get(mon_item)) begin
            if (mon_item.Pattern_Done === 1'b1)
              done_seen = 1'b1;
          end
          wait_cnt++;
        end

        if (!done_seen)
          `uvm_error("SBRX_CFG_SEQ", "Timed out waiting for Pattern_Done == 1")
        else
          `uvm_info("SBRX_CFG_SEQ", $sformatf("Observed Pattern_Done after %0d SBCLK cycles", wait_cnt), UVM_LOW)
      end
    endcase
  endtask
endclass

`endif // SBTX_TOP_SBRX_CFG_SEQ_SVH
