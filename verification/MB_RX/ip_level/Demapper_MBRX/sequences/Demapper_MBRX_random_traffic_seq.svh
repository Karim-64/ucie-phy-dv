`ifndef DEMAPPER_MBRX_RANDOM_TRAFFIC_VSEQ_SVH
`define DEMAPPER_MBRX_RANDOM_TRAFFIC_VSEQ_SVH

// Randomized traffic virtual sequence. Each iteration either runs a
// simultaneous reset on both domains, or one legal randomized chunk.
// L_RST_n is held deasserted by Demapper_MBRX_LCLK_hold_rst_seq in the
// parent vseq; LCLK reset sequences grab the LCLK sequencer to preempt it.
class Demapper_MBRX_random_traffic_vseq extends uvm_sequence#(uvm_sequence_item);
  `uvm_object_utils(Demapper_MBRX_random_traffic_vseq)
  `uvm_declare_p_sequencer(Demapper_MBRX_vseqr)

  typedef enum {TRAFFIC, RESET} kind_e;
  rand kind_e kind;
  int unsigned n_iters = 100;

  constraint c_kind { kind dist {RESET := 5, TRAFFIC := 95}; }

  function new(string name = "Demapper_MBRX_random_traffic_vseq");
    super.new(name);
  endfunction

  task do_reset();
    Demapper_MBRX_MB_rst_seq   mb_rst;
    Demapper_MBRX_LCLK_rst_seq lclk_rst;
    int unsigned n;

    n = $urandom_range(2, 6);
    mb_rst   = Demapper_MBRX_MB_rst_seq::type_id::create("mb_rst");
    lclk_rst = Demapper_MBRX_LCLK_rst_seq::type_id::create("lclk_rst");
    mb_rst.n_cycles   = n;
    lclk_rst.n_cycles = n;

    `uvm_info(get_type_name(),
      $sformatf("[iter choice: RESET] both domains, %0d cycles", n), UVM_LOW)

    fork
      if (p_sequencer.MB_seqr != null)
        mb_rst.start(p_sequencer.MB_seqr);
      if (p_sequencer.LCLK_seqr != null)
        lclk_rst.start(p_sequencer.LCLK_seqr);
    join
  endtask

  //-------------------------------------------------------------------
  // One legal, fully-randomized chunk (width/error/gap/width-update are
  // each randomized inside Demapper_MBRX_MB_one_random_chunk_seq's own
  // constraints).
  //-------------------------------------------------------------------
  task do_traffic();
    Demapper_MBRX_MB_one_random_chunk_seq chunk;
    Demapper_MBRX_LCLK_hold_rst_seq hold;
    chunk = Demapper_MBRX_MB_one_random_chunk_seq::type_id::create("chunk");
    hold = Demapper_MBRX_LCLK_hold_rst_seq::type_id::create("hold");
    if (!chunk.randomize())
      `uvm_fatal(get_type_name(), "chunk randomize failed")

  fork
    begin
      if (p_sequencer.LCLK_seqr != null)
        hold.start(p_sequencer.LCLK_seqr);
    end

    begin
      if (p_sequencer.MB_seqr != null)
        chunk.start(p_sequencer.MB_seqr);
    end
  join
  endtask

  virtual task body();

    if (!this.randomize())
      `uvm_fatal(get_type_name(), "randomize failed")

    `uvm_info(get_type_name(),
      $sformatf("Start Demapper random-traffic vseq, %0d iterations", 100), UVM_LOW)

    repeat (200) begin
      if (!this.randomize())
        `uvm_fatal(get_type_name(), "choice randomize failed")

      case (kind)
        RESET:   do_reset();
        TRAFFIC: do_traffic();
      endcase
    end

    `uvm_info(get_type_name(), "Finished Demapper random-traffic vseq", UVM_LOW)
  endtask
endclass

`endif // DEMAPPER_MBRX_RANDOM_TRAFFIC_VSEQ_SVH