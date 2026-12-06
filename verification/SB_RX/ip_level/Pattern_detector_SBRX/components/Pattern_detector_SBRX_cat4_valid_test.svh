`ifndef PATTERN_DETECTOR_SBRX_CAT4_VALID_TEST_SVH
`define PATTERN_DETECTOR_SBRX_CAT4_VALID_TEST_SVH

class Pattern_detector_SBRX_cat4_valid_test extends Pattern_detector_SBRX_base_test;
  `uvm_component_utils(Pattern_detector_SBRX_cat4_valid_test)

  function new(string name = "Pattern_detector_SBRX_cat4_valid_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    cat4_seq = Pattern_detector_SBRX_cat4_valid_sequence::type_id::create("cat4_seq");
    `uvm_info("CAT4_TEST", "Starting CAT-04: Input Qualification (data_valid) Sequence", UVM_LOW)
    cat4_seq.start(env.agt.seqr);
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT4_VALID_TEST_SVH
