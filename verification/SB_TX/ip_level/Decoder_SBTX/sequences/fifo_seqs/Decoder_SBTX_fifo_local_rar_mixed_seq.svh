`ifndef DECODER_SBTX_FIFO_LOCAL_RAR_MIXED_SEQ_SVH
`define DECODER_SBTX_FIFO_LOCAL_RAR_MIXED_SEQ_SVH

class Decoder_SBTX_fifo_local_rar_mixed_seq extends Decoder_SBTX_fifo_base_seq;
  `uvm_object_utils(Decoder_SBTX_fifo_local_rar_mixed_seq)

  int unsigned num_pkts = 10;

  function new(string name = "Decoder_SBTX_fifo_local_rar_mixed_seq");
    super.new(name);
  endfunction

  // Alternating Local RAR Reads (32b & 64b) and Local RAR Writes
  virtual task body();
    for (int unsigned i = 0; i < num_pkts; i++) begin
      bit is_write = i[0];
      bit is_64b   = i[1];

      // Beat 1: Header
      wait_for_rd_en();
      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
      assert (req.randomize() with {
        empty_flag              == 1'b0;
        is_data_payload         == 1'b0;
        reg_acc_marker_out      == 1'b1;
        data_marker_out         == local::is_write;
        reg_acc_data_marker_out == local::is_64b;
        comp_marker_out         == 1'b0;
        dst_id                  == 1'b0;
      }) else `uvm_fatal("FIFO_LOCAL_RAR_MIX_SEQ", "Header randomization failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);

      // Beat 2: Payload on writes
      if (is_write) begin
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
        }) else `uvm_fatal("FIFO_LOCAL_RAR_MIX_SEQ", "Payload randomization failed")
        p_sequencer.seqr_aport.write(req);
        finish_item(req);
      end

      drive_fifo_idle(2);
    end

    drive_fifo_idle(8);
  endtask
endclass

`endif // DECODER_SBTX_FIFO_LOCAL_RAR_MIXED_SEQ_SVH
