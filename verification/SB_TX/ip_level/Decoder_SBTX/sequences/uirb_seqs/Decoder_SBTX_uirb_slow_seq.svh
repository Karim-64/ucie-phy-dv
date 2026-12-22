`ifndef DECODER_SBTX_UIRB_SLOW_SEQ_SVH
`define DECODER_SBTX_UIRB_SLOW_SEQ_SVH

class Decoder_SBTX_uirb_slow_seq extends Decoder_SBTX_uirb_base_seq;
  `uvm_object_utils(Decoder_SBTX_uirb_slow_seq)

  function new(string name = "Decoder_SBTX_uirb_slow_seq");
    super.new(name);
  endfunction

  virtual task body();
    forever begin
      if (!Decoder_SBTX_uirb_sequence_item::req_pending) begin
        wait_for_uirb_en();
      end
      else begin
        p_sequencer.seqr_fifo.get(mon_item);
      end

      req = Decoder_SBTX_uirb_sequence_item::type_id::create("req");
      start_item(req);
      req.uirb_be    = (mon_item != null) ? mon_item.uirb_be    : '0;
      req.uirb_wr_en = (mon_item != null) ? mon_item.uirb_wr_en : '0;
      req.uirb_rd_en = (mon_item != null) ? mon_item.uirb_rd_en : '0;
      req.uirb_addr  = (mon_item != null) ? mon_item.uirb_addr  : '0;
      req.uirb_data  = (mon_item != null) ? mon_item.uirb_data  : '0;

      assert (req.randomize() with {
        done_delay == 4;
      }) else `uvm_fatal("UIRB_SLOW_SEQ", "Randomization failed")

      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
  endtask
endclass

`endif // DECODER_SBTX_UIRB_SLOW_SEQ_SVH
