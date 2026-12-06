`ifndef PATTERN_DETECTOR_SBRX_CAT1_RESET_TEST_SVH
`define PATTERN_DETECTOR_SBRX_CAT1_RESET_TEST_SVH

class Pattern_detector_SBRX_cat1_reset_test extends Pattern_detector_SBRX_base_test;
  `uvm_component_utils(Pattern_detector_SBRX_cat1_reset_test)

  function new(string name = "Pattern_detector_SBRX_cat1_reset_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    cat1_seq = Pattern_detector_SBRX_cat1_reset_sequence::type_id::create("cat1_seq");
    `uvm_info("CAT1_TEST", "Starting CAT-01: Reset & Initialization Sequence", UVM_LOW)
    cat1_seq.start(env.agt.seqr);
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT1_RESET_TEST_SVH
