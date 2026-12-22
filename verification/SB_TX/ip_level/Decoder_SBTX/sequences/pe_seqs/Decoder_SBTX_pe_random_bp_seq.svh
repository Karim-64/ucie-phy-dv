`ifndef DECODER_SBTX_PE_RANDOM_BP_SEQ_SVH
`define DECODER_SBTX_PE_RANDOM_BP_SEQ_SVH

class Decoder_SBTX_pe_random_bp_seq extends Decoder_SBTX_pe_base_seq;
  `uvm_object_utils(Decoder_SBTX_pe_random_bp_seq)

  function new(string name = "Decoder_SBTX_pe_random_bp_seq");
    super.new(name);
  endfunction

  virtual task body();
    forever begin
      p_sequencer.seqr_fifo.get(mon_item);

      req = Decoder_SBTX_pe_sequence_item::type_id::create("req");
      start_item(req);
      req.d2d_en      = (mon_item != null) ? mon_item.d2d_en      : 1'b0;
      req.data_marker = (mon_item != null) ? mon_item.data_marker : 1'b0;
      req.comp_marker = (mon_item != null) ? mon_item.comp_marker : 1'b0;

      assert (req.randomize() with {
        d2d_resend_req dist {1'b0 := 70, 1'b1 := 30};
      }) else `uvm_fatal("PE_RANDOM_BP_SEQ", "Randomization failed")

      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
  endtask
endclass

`endif // DECODER_SBTX_PE_RANDOM_BP_SEQ_SVH
