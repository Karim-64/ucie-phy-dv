`ifndef PATTERN_DETECTOR_SBRX_CAT5_SEQUENCING_TEST_SVH
`define PATTERN_DETECTOR_SBRX_CAT5_SEQUENCING_TEST_SVH

class Pattern_detector_SBRX_cat5_sequencing_test extends Pattern_detector_SBRX_base_test;
  `uvm_component_utils(Pattern_detector_SBRX_cat5_sequencing_test)

  function new(string name = "Pattern_detector_SBRX_cat5_sequencing_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    cat5_seq = Pattern_detector_SBRX_cat5_sequencing_sequence::type_id::create("cat5_seq");
    `uvm_info("CAT5_TEST", "Starting CAT-05: Output Independence & Sequencing Sequence", UVM_LOW)
    cat5_seq.start(env.agt.seqr);
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT5_SEQUENCING_TEST_SVH
