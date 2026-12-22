`ifndef DECODER_SBTX_PROGRESS_STOP_TEST_SVH
`define DECODER_SBTX_PROGRESS_STOP_TEST_SVH

class Decoder_SBTX_progress_stop_test extends Decoder_SBTX_base_test;
  `uvm_component_utils(Decoder_SBTX_progress_stop_test)

  function new(string name = "Decoder_SBTX_progress_stop_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    Decoder_SBTX_vseq::type_id::set_type_override(
      Decoder_SBTX_progress_stop_vseq::get_type()
    );
  endfunction
endclass

`endif // DECODER_SBTX_PROGRESS_STOP_TEST_SVH
