`ifndef DECODER_SBTX_FIFO_LOCAL_RAR_WRITE_SEQ_SVH
`define DECODER_SBTX_FIFO_LOCAL_RAR_WRITE_SEQ_SVH

class Decoder_SBTX_fifo_local_rar_write_seq extends Decoder_SBTX_fifo_base_seq;
  `uvm_object_utils(Decoder_SBTX_fifo_local_rar_write_seq)

  int unsigned num_writes = 10;

  function new(string name = "Decoder_SBTX_fifo_local_rar_write_seq");
    super.new(name);
  endfunction

  virtual task body();
    for (int unsigned i = 0; i < num_writes; i++) begin
      logic [7:0] be_sel;
      be_sel = (i == 0) ? 8'h0F :
               (i == 1) ? 8'hF0 :
               (i == 2) ? 8'hFF : 8'h00;

      // Beat 1: Local RAR Write Header
      wait_for_rd_en();
      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
      assert (req.randomize() with {
        empty_flag         == 1'b0;
        is_data_payload    == 1'b0;
        msg_ph0.opcode inside {rar_writes};
        dst_id             == 1'b0;
      }) else `uvm_fatal("FIFO_LOCAL_RAR_WR_SEQ", "Header randomization failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);

      // Beat 2: 64-bit Write Data Payload
      wait_for_rd_en();
      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
      assert (req.randomize() with {
        empty_flag              == 1'b0;
        is_data_payload         == 1'b1;
        dst_id                  == 1'b0;
        msg_ph0.opcode inside {rar_writes};
      }) else `uvm_fatal("FIFO_LOCAL_RAR_WR_SEQ", "Payload randomization failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end

    drive_fifo_idle(4);
  endtask
endclass

`endif // DECODER_SBTX_FIFO_LOCAL_RAR_WRITE_SEQ_SVH
