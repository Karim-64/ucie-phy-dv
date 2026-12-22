`ifndef DECODER_SBTX_FIFO_MIXED_STREAM_SEQ_SVH
`define DECODER_SBTX_FIFO_MIXED_STREAM_SEQ_SVH

class Decoder_SBTX_fifo_mixed_stream_seq extends Decoder_SBTX_fifo_base_seq;
  `uvm_object_utils(Decoder_SBTX_fifo_mixed_stream_seq)

  function new(string name = "Decoder_SBTX_fifo_mixed_stream_seq");
    super.new(name);
  endfunction

  // Continuous mixed stream (empty_flag == 0 held across all cycles; holds head word until rd_en==1)
  // Sends: pkt 0 = D2D Msg w/ data, pkt 1 = Local RAR Write, pkt 2 = Local RAR Read, pkt 3+ = mixed random
  virtual task body();
    Decoder_SBTX_fifo_sequence_item head_item;
    int unsigned pkt_idx = 0;

    // Initial head beat (pkt 0: D2D message with data, held until rd_en == 1)
    head_item = Decoder_SBTX_fifo_sequence_item::type_id::create("head_item");
    head_item.rd_en = 1'b0;
    assert (head_item.randomize() with {
      empty_flag         == 1'b0;
      is_data_payload    == 1'b0;
      reg_acc_marker_out == 1'b0;
      comp_marker_out    == 1'b0;
      data_marker_out    == 1'b1;
    }) else `uvm_fatal("FIFO_MIXED_STREAM_SEQ", "Initial randomization failed")

    forever begin
      p_sequencer.seqr_fifo.get(mon_item);
      if (mon_item.rd_en === 1'b1) begin
        if (!Decoder_SBTX_fifo_sequence_item::prev_data_marker) begin
          pkt_idx++;
        end
        head_item = Decoder_SBTX_fifo_sequence_item::type_id::create("head_item");
        head_item.rd_en = 1'b1;
        if (Decoder_SBTX_fifo_sequence_item::prev_data_marker) begin
          assert (head_item.randomize() with {
            empty_flag      == 1'b0;
            is_data_payload == 1'b1;
          }) else `uvm_fatal("FIFO_MIXED_STREAM_SEQ", "Payload beat randomization failed")
        end
        else if (pkt_idx == 1) begin
          assert (head_item.randomize() with {
            empty_flag         == 1'b0;
            is_data_payload    == 1'b0;
            reg_acc_marker_out == 1'b1;
            data_marker_out    == 1'b1;
            comp_marker_out    == 1'b0;
            dst_id             == 1'b0;
          }) else `uvm_fatal("FIFO_MIXED_STREAM_SEQ", "Local RAR Write randomization failed")
        end
        else if (pkt_idx == 2) begin
          assert (head_item.randomize() with {
            empty_flag         == 1'b0;
            is_data_payload    == 1'b0;
            reg_acc_marker_out == 1'b1;
            data_marker_out    == 1'b0;
            comp_marker_out    == 1'b0;
            dst_id             == 1'b0;
          }) else `uvm_fatal("FIFO_MIXED_STREAM_SEQ", "Local RAR Read randomization failed")
        end
        else begin
          assert (head_item.randomize() with {
            empty_flag == 1'b0;
          }) else `uvm_fatal("FIFO_MIXED_STREAM_SEQ", "Next beat randomization failed")
        end
      end

      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.empty_flag              = 1'b0;
      req.interface_message       = head_item.interface_message;
      req.data_marker_out         = head_item.data_marker_out;
      req.reg_acc_marker_out      = head_item.reg_acc_marker_out;
      req.reg_acc_data_marker_out = head_item.reg_acc_data_marker_out;
      req.comp_marker_out         = head_item.comp_marker_out;
      req.rd_ack                  = (mon_item.rd_en === 1'b1);
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end

    drive_fifo_idle(2);
  endtask
endclass

`endif // DECODER_SBTX_FIFO_MIXED_STREAM_SEQ_SVH
