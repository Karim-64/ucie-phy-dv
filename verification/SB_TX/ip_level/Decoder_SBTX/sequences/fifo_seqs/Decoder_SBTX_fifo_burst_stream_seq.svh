`ifndef DECODER_SBTX_FIFO_BURST_STREAM_SEQ_SVH
`define DECODER_SBTX_FIFO_BURST_STREAM_SEQ_SVH

class Decoder_SBTX_fifo_burst_stream_seq extends Decoder_SBTX_fifo_base_seq;
  `uvm_object_utils(Decoder_SBTX_fifo_burst_stream_seq)

  int unsigned num_pkts = 32;

  function new(string name = "Decoder_SBTX_fifo_burst_stream_seq");
    super.new(name);
  endfunction

  // Zero-bubble back-to-back stream: holds empty_flag == 0 continuously across num_pkts packets
  virtual task body();
    Decoder_SBTX_fifo_sequence_item head_item;
    int unsigned pkt_cnt = 0;

    Decoder_SBTX_fifo_sequence_item::reset_history();

    head_item = Decoder_SBTX_fifo_sequence_item::type_id::create("head_item");
    head_item.rd_en = 1'b0;
    assert (head_item.randomize() with {
      empty_flag      == 1'b0;
      is_data_payload == 1'b0;
      dst_id dist {1'b0 := 60, 1'b1 := 40};
    }) else `uvm_fatal("FIFO_BURST_SEQ", "Initial header randomization failed")

    // Keep feeding zero-bubble beats until num_pkts packets (and any trailing payload) finish
    while (1) begin
      p_sequencer.seqr_fifo.get(mon_item);
      if (mon_item.rd_en === 1'b1) begin
        Decoder_SBTX_fifo_sequence_item::prev_is_data     = head_item.is_data_payload;
        Decoder_SBTX_fifo_sequence_item::prev_data_marker = (~head_item.is_data_payload) & head_item.data_marker_out;

        if (!head_item.is_data_payload) begin
          pkt_cnt++;
          // If last header has no payload, we are done after driving one acknowledge beat
          if (pkt_cnt >= num_pkts && !head_item.data_marker_out) begin
            req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
            start_item(req);
            req.empty_flag              = 1'b1;
            req.interface_message       = '0;
            req.data_marker_out         = 1'b0;
            req.reg_acc_marker_out      = 1'b0;
            req.reg_acc_data_marker_out = 1'b0;
            req.comp_marker_out         = 1'b0;
            req.rd_ack                  = 1'b1;
            p_sequencer.seqr_aport.write(req);
            finish_item(req);
            break;
          end
        end
        else if (pkt_cnt >= num_pkts) begin
          // Just popped trailing payload beat -> stop stream cleanly
          req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
          start_item(req);
          req.empty_flag              = 1'b1;
          req.interface_message       = '0;
          req.data_marker_out         = 1'b0;
          req.reg_acc_marker_out      = 1'b0;
          req.reg_acc_data_marker_out = 1'b0;
          req.comp_marker_out         = 1'b0;
          req.rd_ack                  = 1'b1;
          p_sequencer.seqr_aport.write(req);
          finish_item(req);
          break;
        end

        head_item = Decoder_SBTX_fifo_sequence_item::type_id::create("head_item");
        head_item.rd_en = 1'b1;
        assert (head_item.randomize() with {
          empty_flag == 1'b0;
          if (!Decoder_SBTX_fifo_sequence_item::prev_data_marker) {
            is_data_payload == 1'b0;
            dst_id dist {1'b0 := 60, 1'b1 := 40};
          } else {
            is_data_payload         == 1'b1;
            reg_acc_marker_out      == 1'b0;
            data_marker_out         == 1'b0;
            reg_acc_data_marker_out == 1'b0;
            comp_marker_out         == 1'b0;
            dst_id                  == 1'b0;
          }
        }) else `uvm_fatal("FIFO_BURST_SEQ", "Next beat randomization failed")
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

    drive_fifo_idle(6);
  endtask
endclass

`endif // DECODER_SBTX_FIFO_BURST_STREAM_SEQ_SVH
