`ifndef DECODER_SBTX_FIFO_NON_ACTIVE_DISCARD_SEQ_SVH
`define DECODER_SBTX_FIFO_NON_ACTIVE_DISCARD_SEQ_SVH

class Decoder_SBTX_fifo_non_active_discard_seq extends Decoder_SBTX_fifo_base_seq;
  `uvm_object_utils(Decoder_SBTX_fifo_non_active_discard_seq)

  int unsigned num_pkts = 18;

  function new(string name = "Decoder_SBTX_fifo_non_active_discard_seq");
    super.new(name);
  endfunction

  virtual task body();
    for (int unsigned i = 0; i < num_pkts; i++) begin
      int unsigned pkt_cls = i % 3; // 0: Local RAR, 1: SB Msg, 2: Completion
      bit          has_data;

      // Beat 1: Header
      wait_for_rd_en();
      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
      assert (req.randomize() with {
        empty_flag      == 1'b0;
        is_data_payload == 1'b0;
        if (local::pkt_cls == 0) {
          reg_acc_marker_out == 1'b1;
          dst_id             == 1'b0;
          comp_marker_out    == 1'b0;
        }
        else if (local::pkt_cls == 1) {
          reg_acc_marker_out == 1'b0;
          comp_marker_out    == 1'b0;
        }
        else {
          reg_acc_marker_out == 1'b0;
          comp_marker_out    == 1'b1;
        }
        data_marker_out dist {1'b0 := 50, 1'b1 := 50};
      }) else `uvm_fatal("FIFO_NA_DISCARD_SEQ", "Header randomization failed")
      has_data = req.data_marker_out;
      p_sequencer.seqr_aport.write(req);
      finish_item(req);

      // Beat 2: Payload when data_marker_out == 1
      if (has_data) begin
        wait_for_rd_en();
        req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
        start_item(req);
        req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
        assert (req.randomize() with {
          empty_flag              == 1'b0;
          is_data_payload         == 1'b1;
          reg_acc_marker_out      == 1'b0;
          data_marker_out         == 1'b0;
          reg_acc_data_marker_out == 1'b0;
          comp_marker_out         == 1'b0;
          dst_id                  == 1'b0;
        }) else `uvm_fatal("FIFO_NA_DISCARD_SEQ", "Payload randomization failed")
        p_sequencer.seqr_aport.write(req);
        finish_item(req);
      end

      drive_fifo_idle(2);
    end

    drive_fifo_idle(3);
  endtask
endclass

`endif // DECODER_SBTX_FIFO_NON_ACTIVE_DISCARD_SEQ_SVH
