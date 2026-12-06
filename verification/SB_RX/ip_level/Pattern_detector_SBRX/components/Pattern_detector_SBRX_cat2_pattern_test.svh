`ifndef PATTERN_DETECTOR_SBRX_CAT2_PATTERN_TEST_SVH
`define PATTERN_DETECTOR_SBRX_CAT2_PATTERN_TEST_SVH

class Pattern_detector_SBRX_cat2_pattern_test extends Pattern_detector_SBRX_base_test;
  `uvm_component_utils(Pattern_detector_SBRX_cat2_pattern_test)

  function new(string name = "Pattern_detector_SBRX_cat2_pattern_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    cat2_seq = Pattern_detector_SBRX_cat2_pattern_sequence::type_id::create("cat2_seq");
    `uvm_info("CAT2_TEST", "Starting CAT-02: Clock Pattern Detection Sequence", UVM_LOW)
    cat2_seq.start(env.agt.seqr);
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT2_PATTERN_TEST_SVH
