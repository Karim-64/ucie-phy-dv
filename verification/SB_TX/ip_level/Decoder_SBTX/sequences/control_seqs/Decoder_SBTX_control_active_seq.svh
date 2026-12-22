`ifndef DECODER_SBTX_CONTROL_ACTIVE_SEQ_SVH
`define DECODER_SBTX_CONTROL_ACTIVE_SEQ_SVH

class Decoder_SBTX_control_active_seq extends Decoder_SBTX_control_base_seq;
  `uvm_object_utils(Decoder_SBTX_control_active_seq)

  logic fixed_pstop = 1'b0;

  function new(string name = "Decoder_SBTX_control_active_seq");
    super.new(name);
  endfunction

  virtual task body();
    forever begin
      drive_control_item(.rst_n(1'b1), .state(ACTIVE), .progress_stop(fixed_pstop), .wait_mon(1'b1));
    end
  endtask
endclass

`endif // DECODER_SBTX_CONTROL_ACTIVE_SEQ_SVH
