`ifndef DECODER_SBTX_FIFO_4PKT_BUNDLE_SEQ_SVH
`define DECODER_SBTX_FIFO_4PKT_BUNDLE_SEQ_SVH

class Decoder_SBTX_fifo_4pkt_bundle_seq extends Decoder_SBTX_fifo_base_seq;
  `uvm_object_utils(Decoder_SBTX_fifo_4pkt_bundle_seq)

  function new(string name = "Decoder_SBTX_fifo_4pkt_bundle_seq");
    super.new(name);
  endfunction

  // 4-packet bundle: (0) Local RAR Rd, (1) Local RAR Wr, (2) Remote RAR w/ data, (3) SB Comp
  virtual task body();
    // Packet 1: Local RAR Read (hold header through decode cycle)
    wait_for_rd_en();
    for (int beat = 0; beat < 2; beat++) begin
      if (beat > 0) p_sequencer.seqr_fifo.get(mon_item);
      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
      assert (req.randomize() with {
        empty_flag == 1'b0; is_data_payload == 1'b0;
        reg_acc_marker_out == 1'b1; data_marker_out == 1'b0; comp_marker_out == 1'b0; dst_id == 1'b0;
      }) else `uvm_fatal("FIFO_4PKT_SEQ", "Local RAR Rd failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
    drive_fifo_idle(2);

    // Packet 2: Local RAR Write (Header + Data)
    wait_for_rd_en();
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
    assert (req.randomize() with {
      empty_flag == 1'b0; is_data_payload == 1'b0;
      reg_acc_marker_out == 1'b1; data_marker_out == 1'b1; comp_marker_out == 1'b0; dst_id == 1'b0;
    }) else `uvm_fatal("FIFO_4PKT_SEQ", "Local RAR Wr Hdr failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);

    wait_for_rd_en();
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
    assert (req.randomize() with {
      empty_flag == 1'b0; is_data_payload == 1'b1;
      reg_acc_marker_out == 1'b0; data_marker_out == 1'b0; reg_acc_data_marker_out == 1'b0; comp_marker_out == 1'b0; dst_id == 1'b0;
    }) else `uvm_fatal("FIFO_4PKT_SEQ", "Local RAR Wr Data failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);
    drive_fifo_idle(2);

    // Packet 3: Remote RAR with Data (Header + Data)
    wait_for_rd_en();
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
    assert (req.randomize() with {
      empty_flag == 1'b0; is_data_payload == 1'b0;
      reg_acc_marker_out == 1'b1; data_marker_out == 1'b1; comp_marker_out == 1'b0; dst_id == 1'b1;
    }) else `uvm_fatal("FIFO_4PKT_SEQ", "Remote RAR Hdr failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);

    wait_for_rd_en();
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
    assert (req.randomize() with {
      empty_flag == 1'b0; is_data_payload == 1'b1;
      reg_acc_marker_out == 1'b0; data_marker_out == 1'b0; reg_acc_data_marker_out == 1'b0; comp_marker_out == 1'b0; dst_id == 1'b0;
    }) else `uvm_fatal("FIFO_4PKT_SEQ", "Remote RAR Data failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);
    drive_fifo_idle(2);

    // Packet 4: SB Completion (without data)
    wait_for_rd_en();
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
    assert (req.randomize() with {
      empty_flag == 1'b0; is_data_payload == 1'b0;
      reg_acc_marker_out == 1'b0; data_marker_out == 1'b0; comp_marker_out == 1'b1; dst_id == 1'b0;
    }) else `uvm_fatal("FIFO_4PKT_SEQ", "SB Comp failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);

    // Drain to IDLE before switching LTSM state
    drive_fifo_idle(6);
  endtask
endclass

`endif // DECODER_SBTX_FIFO_4PKT_BUNDLE_SEQ_SVH
