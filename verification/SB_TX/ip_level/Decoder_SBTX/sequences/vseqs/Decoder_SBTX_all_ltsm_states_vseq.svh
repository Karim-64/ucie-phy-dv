`ifndef DECODER_SBTX_ALL_LTSM_STATES_VSEQ_SVH
`define DECODER_SBTX_ALL_LTSM_STATES_VSEQ_SVH

class Decoder_SBTX_all_ltsm_states_vseq extends Decoder_SBTX_vseq;
  `uvm_object_utils(Decoder_SBTX_all_ltsm_states_vseq)

  Decoder_SBTX_uirb_reactive_seq    uirb_seq;
  Decoder_SBTX_pe_grant_seq         pe_seq;

  function new(string name = "Decoder_SBTX_all_ltsm_states_vseq");
    super.new(name);
  endfunction

  virtual task run_bundle_in_state(LTSM_state_e target_state);
    Decoder_SBTX_control_non_active_seq ctrl_st_seq;
    Decoder_SBTX_fifo_4pkt_bundle_seq   fifo_bundle;

    ctrl_st_seq = Decoder_SBTX_control_non_active_seq::type_id::create("ctrl_st_seq");
    ctrl_st_seq.use_fixed_state = 1'b1;
    ctrl_st_seq.fixed_state     = target_state;
    ctrl_st_seq.randomize_pstop = 1'b0;
    ctrl_st_seq.fixed_pstop     = 1'b0;
    ctrl_st_seq.hold_cycles     = 1;
    ctrl_st_seq.run_forever     = 1'b0;

    fifo_bundle = Decoder_SBTX_fifo_4pkt_bundle_seq::type_id::create("fifo_bundle");

    if (p_sequencer.control_seqr != null) ctrl_st_seq.start(p_sequencer.control_seqr);
    if (p_sequencer.fifo_seqr    != null) fifo_bundle.start(p_sequencer.fifo_seqr);
  endtask

  task body();
    LTSM_state_e state_sweep[10] = '{
      RESET, SBINIT, MBINIT, MBTRAIN, LINKINIT,
      ACTIVE, PHYRETRAIN, ACTIVE, TRAINERROR, ACTIVE
    };

    super.body();

    uirb_seq      = Decoder_SBTX_uirb_reactive_seq::type_id::create("uirb_seq");
    pe_seq        = Decoder_SBTX_pe_grant_seq::type_id::create("pe_seq");
    uirb_seq.min_delay = 1;
    uirb_seq.max_delay = 2;

    `uvm_info("DECODER_SBTX_VSEQ", "Starting all LTSM states sweep scenario", UVM_LOW)

    // Start background UIRB & PE responders alongside sequential state sweep
    fork
      begin
        foreach (state_sweep[i]) begin
          run_bundle_in_state(state_sweep[i]);
        end
      end
      if (p_sequencer.uirb_seqr != null) uirb_seq.start(p_sequencer.uirb_seqr);
      if (p_sequencer.pe_seqr   != null) pe_seq.start(p_sequencer.pe_seqr);
    join_any
    disable fork;
    if (p_sequencer.uirb_seqr != null) p_sequencer.uirb_seqr.stop_sequences();
    if (p_sequencer.pe_seqr   != null) p_sequencer.pe_seqr.stop_sequences();
  endtask
endclass

`endif // DECODER_SBTX_ALL_LTSM_STATES_VSEQ_SVH
