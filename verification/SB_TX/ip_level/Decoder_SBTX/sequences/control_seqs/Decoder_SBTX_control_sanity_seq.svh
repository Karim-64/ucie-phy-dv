`ifndef DECODER_SBTX_CONTROL_SANITY_SEQ_SVH
`define DECODER_SBTX_CONTROL_SANITY_SEQ_SVH

class Decoder_SBTX_control_sanity_seq extends Decoder_SBTX_control_base_seq;
  `uvm_object_utils(Decoder_SBTX_control_sanity_seq)

  function new(string name = "Decoder_SBTX_control_sanity_seq");
    super.new(name);
  endfunction

  virtual task body();
    reset;
    // super.body();
    repeat (21) begin
      req = Decoder_SBTX_control_sequence_item::type_id::create("req");
      start_item(req);
      assert (req.randomize() with {
        rst_n == 1'b1;
        state == ACTIVE;
        progress_stop == 0;
      }) else `uvm_fatal("CONTROL_SANITY_SEQ", "Randomization failed")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
  endtask
endclass

`endif // DECODER_SBTX_CONTROL_SANITY_SEQ_SVH
