`ifndef DECODER_SBTX_UIRB_IDLE_SEQ_SVH
`define DECODER_SBTX_UIRB_IDLE_SEQ_SVH

class Decoder_SBTX_uirb_idle_seq extends Decoder_SBTX_uirb_base_seq;
  `uvm_object_utils(Decoder_SBTX_uirb_idle_seq)

  function new(string name = "Decoder_SBTX_uirb_idle_seq");
    super.new(name);
  endfunction

  virtual task body();
    forever begin
      drive_uirb_idle(.cycles(1), .wait_mon(1'b1));
    end
  endtask
endclass

`endif // DECODER_SBTX_UIRB_IDLE_SEQ_SVH
