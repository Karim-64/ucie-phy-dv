`ifndef PATTERN_DETECTOR_SBRX_CAT6_CORNER_TEST_SVH
`define PATTERN_DETECTOR_SBRX_CAT6_CORNER_TEST_SVH

class Pattern_detector_SBRX_cat6_corner_test extends Pattern_detector_SBRX_base_test;
  `uvm_component_utils(Pattern_detector_SBRX_cat6_corner_test)

  function new(string name = "Pattern_detector_SBRX_cat6_corner_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    cat6_seq = Pattern_detector_SBRX_cat6_corner_sequence::type_id::create("cat6_seq");
    `uvm_info("CAT6_TEST", "Starting CAT-06: Corner Cases & Bit-Level Stress Sequence", UVM_LOW)
    cat6_seq.start(env.agt.seqr);
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT6_CORNER_TEST_SVH
