`ifndef DECODER_SBTX_PE_SANITY_SEQ_SVH
`define DECODER_SBTX_PE_SANITY_SEQ_SVH

class Decoder_SBTX_pe_sanity_seq extends Decoder_SBTX_pe_base_seq;
  `uvm_object_utils(Decoder_SBTX_pe_sanity_seq)

  function new(string name = "Decoder_SBTX_pe_sanity_seq");
    super.new(name);
  endfunction

  virtual task body();
    super.body();
    repeat (22) begin
      p_sequencer.seqr_fifo.get(mon_item);

      req = Decoder_SBTX_pe_sequence_item::type_id::create("req");
      start_item(req);
      req.data_marker = (mon_item != null) ? mon_item.data_marker : 1'b0;
      req.comp_marker = (mon_item != null) ? mon_item.comp_marker : 1'b0;
      req.d2d_en      = (mon_item != null) ? mon_item.d2d_en : 1'b0;
      assert (req.randomize() with {d2d_resend_req == 0;})
        else `uvm_fatal("PE_sanity_SEQ", "Randomization failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
  endtask
endclass

`endif // DECODER_SBTX_PE_SANITY_SEQ_SVH
