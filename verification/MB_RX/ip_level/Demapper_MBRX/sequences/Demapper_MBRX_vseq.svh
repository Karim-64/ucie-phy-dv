`ifndef DEMAPPER_MBRX_VSEQ_SVH
`define DEMAPPER_MBRX_VSEQ_SVH

class Demapper_MBRX_vseq extends uvm_sequence#(uvm_sequence_item);
  `uvm_object_utils(Demapper_MBRX_vseq)
  `uvm_declare_p_sequencer(Demapper_MBRX_vseqr)

  Demapper_MBRX_MB_rst_seq rst_seq;
  Demapper_MBRX_LCLK_rst_seq lclk_rst_seq;
  Demapper_MBRX_LCLK_hold_rst_seq lclk_hold_seq;
  Demapper_MBRX_MB_width_update_seq width_update_seq;
  Demapper_MBRX_MB_active_seq active_seq;
  Demapper_MBRX_reset_mid_traffic_vseq mid_rst_seq;
  Demapper_MBRX_MB_end_of_traffic_seq end_of_traffic_seq;
  Demapper_MBRX_MB_exit_active_seq exit_active_seq;
  Demapper_MBRX_MB_fifo_full_seq fifo_full_seq;
  Demapper_MBRX_MB_non_active_seq non_active_seq;
  Demapper_MBRX_random_traffic_vseq random_traffic_seq;

  function new(string name = "Demapper_MBRX_vseq");
    super.new(name);
  endfunction

  task start_both_resets(int unsigned n_cycles = 3);
    rst_seq = Demapper_MBRX_MB_rst_seq::type_id::create("rst_seq");
    lclk_rst_seq = Demapper_MBRX_LCLK_rst_seq::type_id::create("lclk_rst_seq");
    rst_seq.n_cycles = n_cycles;
    lclk_rst_seq.n_cycles = n_cycles;

    fork
      if (p_sequencer.MB_seqr != null)
        rst_seq.start(p_sequencer.MB_seqr);
      if (p_sequencer.LCLK_seqr != null)
        lclk_rst_seq.start(p_sequencer.LCLK_seqr);
    join
  endtask

  task body();
    lclk_hold_seq = Demapper_MBRX_LCLK_hold_rst_seq::type_id::create("lclk_hold_seq");
    width_update_seq = Demapper_MBRX_MB_width_update_seq::type_id::create("width_update_seq");
    active_seq = Demapper_MBRX_MB_active_seq::type_id::create("active_seq");
    mid_rst_seq = Demapper_MBRX_reset_mid_traffic_vseq::type_id::create("mid_rst_seq");
    end_of_traffic_seq = Demapper_MBRX_MB_end_of_traffic_seq::type_id::create("end_of_traffic_seq");
    exit_active_seq = Demapper_MBRX_MB_exit_active_seq::type_id::create("exit_active_seq");
    fifo_full_seq = Demapper_MBRX_MB_fifo_full_seq::type_id::create("fifo_full_seq");
    non_active_seq = Demapper_MBRX_MB_non_active_seq::type_id::create("non_active_seq");
    random_traffic_seq = Demapper_MBRX_random_traffic_vseq::type_id::create("random_traffic_seq");

    `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting MB and LCLK reset sequences in parallel", UVM_LOW)
    start_both_resets(3);

    fork
      if (p_sequencer.LCLK_seqr != null)
        lclk_hold_seq.start(p_sequencer.LCLK_seqr);
      begin
        `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting active-data sequence", UVM_LOW)
        if (p_sequencer.MB_seqr != null)
          active_seq.start(p_sequencer.MB_seqr);

        `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting width-update sequence", UVM_LOW)
        if (p_sequencer.MB_seqr != null)
          width_update_seq.start(p_sequencer.MB_seqr);
      end
    join

    fork
      if (p_sequencer.LCLK_seqr != null)
        lclk_hold_seq.start(p_sequencer.LCLK_seqr);
      begin

        `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting end-of-traffic sequence", UVM_LOW)
        if (p_sequencer.MB_seqr != null)
          end_of_traffic_seq.start(p_sequencer.MB_seqr);

        `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting exit-active sequence", UVM_LOW)
        if (p_sequencer.MB_seqr != null)
          exit_active_seq.start(p_sequencer.MB_seqr);

      end
    join

    `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting FIFO-full sequence", UVM_LOW)
    start_both_resets(3);
    if (p_sequencer.MB_seqr != null)
      fifo_full_seq.start(p_sequencer.MB_seqr);

    fork
      if (p_sequencer.LCLK_seqr != null)
        lclk_hold_seq.start(p_sequencer.LCLK_seqr);
      begin
        `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting end-of-traffic sequence", UVM_LOW)
        if (p_sequencer.MB_seqr != null)
          end_of_traffic_seq.start(p_sequencer.MB_seqr);

        `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting exit-active sequence", UVM_LOW)
        if (p_sequencer.MB_seqr != null)
          exit_active_seq.start(p_sequencer.MB_seqr);

        `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting FIFO-full sequence", UVM_LOW)
        start_both_resets(3);
        if (p_sequencer.MB_seqr != null)
          fifo_full_seq.start(p_sequencer.MB_seqr);

        `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting non-active sequence", UVM_LOW)
        if (p_sequencer.MB_seqr != null)
          non_active_seq.start(p_sequencer.MB_seqr);
      end
    join

    `uvm_info("DEMAPPER_MBRX_VSEQ", "Starting random-traffic sequence", UVM_LOW)
        if (p_sequencer.MB_seqr != null)
          random_traffic_seq.start(p_sequencer);

    `uvm_info("DEMAPPER_MBRX_VSEQ", "All Verification Scenarios Completed.", UVM_LOW)
  endtask
endclass

`endif // DEMAPPER_MBRX_VSEQ_SVH
