`ifndef DEMAPPER_MBRX_MB_RESET_MID_TRAFFIC_SEQ_SVH
`define DEMAPPER_MBRX_MB_RESET_MID_TRAFFIC_SEQ_SVH

// Partial chunk on MB, then both domain resets together, then a clean chunk.
class Demapper_MBRX_MB_reset_mid_pre_seq extends Demapper_MBRX_MB_base_seq;
  `uvm_object_utils(Demapper_MBRX_MB_reset_mid_pre_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_MB_sequencer)

  function new(string name = "Demapper_MBRX_MB_reset_mid_pre_seq");
    super.new(name);
  endfunction

  virtual task body();
    drive_mb_item(.valid_detected(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b011));
    repeat (2)
      drive_mb_item(.deser_done(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b011));
  endtask
endclass

class Demapper_MBRX_MB_reset_mid_post_seq extends Demapper_MBRX_MB_base_seq;
  `uvm_object_utils(Demapper_MBRX_MB_reset_mid_post_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_MB_sequencer)

  function new(string name = "Demapper_MBRX_MB_reset_mid_post_seq");
    super.new(name);
  endfunction

  virtual task body();
    send_chunk(.w(3'b011));
    idle(.n(5), .st(_ACTIVE), .w(3'b001));
  endtask
endclass

class Demapper_MBRX_reset_mid_traffic_vseq extends uvm_sequence#(uvm_sequence_item);
  `uvm_object_utils(Demapper_MBRX_reset_mid_traffic_vseq)
  `uvm_declare_p_sequencer(Demapper_MBRX_vseqr)

  int unsigned n_cycles = 3;

  function new(string name = "Demapper_MBRX_reset_mid_traffic_vseq");
    super.new(name);
  endfunction

  virtual task body();
    Demapper_MBRX_MB_reset_mid_pre_seq  pre_seq;
    Demapper_MBRX_MB_rst_seq            mb_rst;
    Demapper_MBRX_LCLK_rst_seq          lclk_rst;
    Demapper_MBRX_MB_reset_mid_post_seq post_seq;

    `uvm_info(get_type_name(), "Start Demapper reset-mid-traffic seq", UVM_LOW)

    pre_seq = Demapper_MBRX_MB_reset_mid_pre_seq::type_id::create("pre_seq");
    if (p_sequencer.MB_seqr != null)
      pre_seq.start(p_sequencer.MB_seqr);

    mb_rst   = Demapper_MBRX_MB_rst_seq::type_id::create("mb_rst");
    lclk_rst = Demapper_MBRX_LCLK_rst_seq::type_id::create("lclk_rst");
    mb_rst.n_cycles   = n_cycles;
    lclk_rst.n_cycles = n_cycles;

    fork
      if (p_sequencer.MB_seqr != null)
        mb_rst.start(p_sequencer.MB_seqr);
      if (p_sequencer.LCLK_seqr != null)
        lclk_rst.start(p_sequencer.LCLK_seqr);
    join

    post_seq = Demapper_MBRX_MB_reset_mid_post_seq::type_id::create("post_seq");
    if (p_sequencer.MB_seqr != null)
      post_seq.start(p_sequencer.MB_seqr);
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_RESET_MID_TRAFFIC_SEQ_SVH
