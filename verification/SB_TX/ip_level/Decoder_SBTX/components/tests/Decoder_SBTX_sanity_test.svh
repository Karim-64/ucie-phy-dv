`ifndef DECODER_SBTX_SANITY_TEST_SVH
`define DECODER_SBTX_SANITY_TEST_SVH

class Decoder_SBTX_sanity_test extends Decoder_SBTX_base_test;
  `uvm_component_utils(Decoder_SBTX_sanity_test)

  function new(string name = "Decoder_SBTX_sanity_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    Decoder_SBTX_vseq::type_id::set_type_override(
      Decoder_SBTX_sanity_vseq::get_type()
    );
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
  endtask
endclass

`endif // DECODER_SBTX_SANITY_TEST_SVH
