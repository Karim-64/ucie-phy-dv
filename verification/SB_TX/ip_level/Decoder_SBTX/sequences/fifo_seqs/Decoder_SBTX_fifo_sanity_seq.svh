`ifndef DECODER_SBTX_FIFO_SANITY_SEQ_SVH
`define DECODER_SBTX_FIFO_SANITY_SEQ_SVH

class Decoder_SBTX_fifo_sanity_seq extends Decoder_SBTX_fifo_base_seq;
  `uvm_object_utils(Decoder_SBTX_fifo_sanity_seq)

  function new(string name = "Decoder_SBTX_fifo_sanity_seq");
    super.new(name);
  endfunction

  virtual task body();
    // 1-word remote d2d
    wait_for_rd_en;
    // p_sequencer.seqr_fifo.get(mon_item);
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
    assert (req.randomize() with {
      empty_flag == 0;
      reg_acc_marker_out == 0;
      data_marker_out == 0;
      comp_marker_out == 0;
    })
      else `uvm_fatal("FIFO_sanity_SEQ", "Randomization failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);

    drive_fifo_idle(3);

    // 32b local rar read
    wait_for_rd_en;
    // p_sequencer.seqr_fifo.get(mon_item);
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
    assert (req.randomize() with {
      empty_flag == 0;
      reg_acc_marker_out == 1;
      data_marker_out == 0;
      reg_acc_data_marker_out == 0;
      dst_id == 0;
    })
      else `uvm_fatal("FIFO_sanity_SEQ", "Randomization failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);

    drive_fifo_idle(3);

    // 32b local rar write (Beat 1: Header, empty_flag == 0 because Beat 2 is queued)
    wait_for_rd_en;
    // p_sequencer.seqr_fifo.get(mon_item);
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
    assert (req.randomize() with {
      empty_flag == 0;
      reg_acc_marker_out == 1;
      data_marker_out == 1;
      dst_id == 0;
    })
      else `uvm_fatal("FIFO_sanity_SEQ", "Randomization failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);

    // 32b local rar write (Beat 2: 64-bit Write Data Payload)
    wait_for_rd_en();
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
    assert (req.randomize() with {
      empty_flag              == 1'b1;
      is_data_payload         == 1'b1;
      reg_acc_marker_out      == 1'b0;
      data_marker_out         == 1'b0;
      reg_acc_data_marker_out == 1'b0;
      dst_id                  == 1'b0;
    }) else `uvm_fatal("FIFO_sanity_SEQ", "Randomization failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);

    drive_fifo_idle(4);

  endtask
endclass

`endif // DECODER_SBTX_FIFO_SANITY_SEQ_SVH
