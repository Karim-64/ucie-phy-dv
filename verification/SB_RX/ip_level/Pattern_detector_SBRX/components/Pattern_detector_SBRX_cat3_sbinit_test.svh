`ifndef PATTERN_DETECTOR_SBRX_CAT3_SBINIT_TEST_SVH
`define PATTERN_DETECTOR_SBRX_CAT3_SBINIT_TEST_SVH

class Pattern_detector_SBRX_cat3_sbinit_test extends Pattern_detector_SBRX_base_test;
  `uvm_component_utils(Pattern_detector_SBRX_cat3_sbinit_test)

  function new(string name = "Pattern_detector_SBRX_cat3_sbinit_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    cat3_seq = Pattern_detector_SBRX_cat3_sbinit_sequence::type_id::create("cat3_seq");
    `uvm_info("CAT3_TEST", "Starting CAT-03: SBINIT Out of Reset Detection Sequence", UVM_LOW)
    cat3_seq.start(env.agt.seqr);
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT3_SBINIT_TEST_SVH
