`ifndef DECODER_SBTX_PE_GRANT_SEQ_SVH
`define DECODER_SBTX_PE_GRANT_SEQ_SVH

class Decoder_SBTX_pe_grant_seq extends Decoder_SBTX_pe_base_seq;
  `uvm_object_utils(Decoder_SBTX_pe_grant_seq)

  function new(string name = "Decoder_SBTX_pe_grant_seq");
    super.new(name);
  endfunction

  virtual task body();
    forever begin
      drive_pe_item(.d2d_resend_req(1'b0), .wait_mon(1'b1));
    end
  endtask
endclass

`endif // DECODER_SBTX_PE_GRANT_SEQ_SVH
