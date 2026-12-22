`ifndef DECODER_SBTX_FIFO_RESET_TARGET_SEQ_SVH
`define DECODER_SBTX_FIFO_RESET_TARGET_SEQ_SVH

class Decoder_SBTX_fifo_reset_target_seq extends Decoder_SBTX_fifo_base_seq;
  `uvm_object_utils(Decoder_SBTX_fifo_reset_target_seq)

  function new(string name = "Decoder_SBTX_fifo_reset_target_seq");
    super.new(name);
  endfunction

  // Lockstep schedule matching Decoder_SBTX_control_mid_reset_seq across all 7 non-IDLE targets
  virtual task body();
    // Target 1: UNSUPPORTED_REQ_H (1 pre + 2 rst=idle)
    p_sequencer.seqr_fifo.get(mon_item);
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = mon_item.rd_en;
    assert (req.randomize() with {
      empty_flag == 1'b0; is_data_payload == 1'b0;
      reg_acc_marker_out == 1'b0; data_marker_out == 1'b0; comp_marker_out == 1'b0;
    }) else `uvm_fatal("FIFO_RST_TARGET_SEQ", "Target 1 failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);
    drive_fifo_idle(.cycles(2), .wait_mon(1'b1));

    // Target 2: UNSUPPORTED_REQ_D (2 pre + 2 rst=idle; releases directly with empty_flag==0)
    repeat (2) begin
      p_sequencer.seqr_fifo.get(mon_item);
      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = mon_item.rd_en;
      assert (req.randomize() with {
        empty_flag == 1'b0; is_data_payload == 1'b0;
        reg_acc_marker_out == 1'b1; data_marker_out == 1'b0; comp_marker_out == 1'b0; dst_id == 1'b1;
      }) else `uvm_fatal("FIFO_RST_TARGET_SEQ", "Target 2 failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
    drive_fifo_idle(.cycles(2), .wait_mon(1'b1));

    // Target 3: D2D_HEADER (1 pre + 1 rst=idle; Remote RAR w/ data)
    p_sequencer.seqr_fifo.get(mon_item);
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = mon_item.rd_en;
    assert (req.randomize() with {
      empty_flag == 1'b0; is_data_payload == 1'b0;
      reg_acc_marker_out == 1'b1; data_marker_out == 1'b1; comp_marker_out == 1'b0; dst_id == 1'b1;
    }) else `uvm_fatal("FIFO_RST_TARGET_SEQ", "Target 3 failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);
    drive_fifo_idle(.cycles(1), .wait_mon(1'b1));

    // Target 4: PRIORITY_ENC_WAIT (3 pre + 2 rst=idle; SB Msg no-data)
    p_sequencer.seqr_fifo.get(mon_item);
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = mon_item.rd_en;
    assert (req.randomize() with {
      empty_flag == 1'b0; is_data_payload == 1'b0;
      reg_acc_marker_out == 1'b0; data_marker_out == 1'b0; comp_marker_out == 1'b0;
    }) else `uvm_fatal("FIFO_RST_TARGET_SEQ", "Target 4 failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);
    drive_fifo_idle(.cycles(4), .wait_mon(1'b1));

    // Target 5: D2D_DATA (2 pre + 3 rst=idle; Local RAR Write)
    repeat (2) begin
      p_sequencer.seqr_fifo.get(mon_item);
      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = mon_item.rd_en;
      assert (req.randomize() with {
        empty_flag == 1'b0; is_data_payload == 1'b0;
        reg_acc_marker_out == 1'b1; data_marker_out == 1'b1; comp_marker_out == 1'b0; dst_id == 1'b0;
      }) else `uvm_fatal("FIFO_RST_TARGET_SEQ", "Target 5 Hdr failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
    drive_fifo_idle(.cycles(3), .wait_mon(1'b1));

    // Target 6: RESP_HEADER (3 pre + 2 rst=idle; Local RAR Read)
    repeat (2) begin
      p_sequencer.seqr_fifo.get(mon_item);
      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = mon_item.rd_en;
      assert (req.randomize() with {
        empty_flag == 1'b0; is_data_payload == 1'b0;
        reg_acc_marker_out == 1'b1; data_marker_out == 1'b0; comp_marker_out == 1'b0; dst_id == 1'b0;
      }) else `uvm_fatal("FIFO_RST_TARGET_SEQ", "Target 6 failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
    drive_fifo_idle(.cycles(3), .wait_mon(1'b1));

    // Target 7: RESP_DATA (6 pre + 2 rst=idle; Local RAR Read)
    repeat (2) begin
      p_sequencer.seqr_fifo.get(mon_item);
      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = mon_item.rd_en;
      assert (req.randomize() with {
        empty_flag == 1'b0; is_data_payload == 1'b0;
        reg_acc_marker_out == 1'b1; data_marker_out == 1'b0; comp_marker_out == 1'b0; dst_id == 1'b0;
      }) else `uvm_fatal("FIFO_RST_TARGET_SEQ", "Target 7 failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
    drive_fifo_idle(.cycles(6), .wait_mon(1'b1));

    // Post-reset recovery: release with empty_flag==1 (3 cyc), then 2 recovery packets (15 cyc)
    drive_fifo_idle(.cycles(3), .wait_mon(1'b1));

    // Recovery pkt 1: Remote RAR w/o data
    p_sequencer.seqr_fifo.get(mon_item);
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = mon_item.rd_en;
    assert (req.randomize() with {
      empty_flag == 1'b0; is_data_payload == 1'b0;
      reg_acc_marker_out == 1'b1; data_marker_out == 1'b0; comp_marker_out == 1'b0; dst_id == 1'b1;
    }) else `uvm_fatal("FIFO_RST_TARGET_SEQ", "Recovery Pkt 1 failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);
    drive_fifo_idle(.cycles(5), .wait_mon(1'b1));

    // Recovery pkt 2: Local RAR Read
    p_sequencer.seqr_fifo.get(mon_item);
    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = mon_item.rd_en;
    assert (req.randomize() with {
      empty_flag == 1'b0; is_data_payload == 1'b0;
      reg_acc_marker_out == 1'b1; data_marker_out == 1'b0; comp_marker_out == 1'b0; dst_id == 1'b0;
    }) else `uvm_fatal("FIFO_RST_TARGET_SEQ", "Recovery Pkt 2 failed")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);
    drive_fifo_idle(.cycles(7), .wait_mon(1'b1));
  endtask
endclass

`endif // DECODER_SBTX_FIFO_RESET_TARGET_SEQ_SVH
