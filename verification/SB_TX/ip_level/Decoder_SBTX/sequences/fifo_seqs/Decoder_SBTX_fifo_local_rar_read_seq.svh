`ifndef DECODER_SBTX_FIFO_LOCAL_RAR_READ_SEQ_SVH
`define DECODER_SBTX_FIFO_LOCAL_RAR_READ_SEQ_SVH

class Decoder_SBTX_fifo_local_rar_read_seq extends Decoder_SBTX_fifo_base_seq;
  `uvm_object_utils(Decoder_SBTX_fifo_local_rar_read_seq)

  int unsigned num_reads = 20;

  function new(string name = "Decoder_SBTX_fifo_local_rar_read_seq");
    super.new(name);
  endfunction

  virtual task body();
    repeat (num_reads) begin
      wait_for_rd_en();
      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;
      assert (req.randomize() with {
        empty_flag         == 1'b0;
        is_data_payload    == 1'b0;
        dst_id             == 1'b0;
        msg_ph0.opcode inside {rar_reads};
      }) else `uvm_fatal("FIFO_LOCAL_RAR_RD_SEQ", "Randomization failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end

    drive_fifo_idle(2);
  endtask
endclass

`endif // DECODER_SBTX_FIFO_LOCAL_RAR_READ_SEQ_SVH
