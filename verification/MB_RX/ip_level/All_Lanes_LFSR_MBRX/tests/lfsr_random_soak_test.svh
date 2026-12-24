`ifndef LFSR_RANDOM_SOAK_TEST_SVH
`define LFSR_RANDOM_SOAK_TEST_SVH

// ---------------------------------------------------------------------------
//  Test 6: Weighted Constrained-Random Soak Stress (TC-26)
//  Runtime plusargs:
//    +NUM_PHASES=<int>        (default 150)
//    +ALLOW_BUG_INJ=<0|1>     (default 1)
// ---------------------------------------------------------------------------
class lfsr_random_soak_test extends All_Lanes_LFSR_MBRX_base_test;
  `uvm_component_utils(lfsr_random_soak_test)

  function new(string name = "lfsr_random_soak_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function All_Lanes_LFSR_MBRX_base_sequence create_test_seq();
    return lfsr_random_soak_seq::type_id::create("seq");
  endfunction

  virtual function void configure_test_seq(All_Lanes_LFSR_MBRX_base_sequence seq);
    lfsr_random_soak_seq soak_seq;
    int unsigned phases  = 150;
    int unsigned bug_inj = 1;

    if (!$cast(soak_seq, seq))
      `uvm_fatal(get_type_name(), "Failed to cast sequence to lfsr_random_soak_seq")

    void'($value$plusargs("NUM_PHASES=%d", phases));
    void'($value$plusargs("ALLOW_BUG_INJ=%d", bug_inj));

    if (!soak_seq.randomize() with {
      num_phases           == phases;
      allow_bug_injections == (bug_inj != 0);
    }) `uvm_fatal(get_type_name(), "Failed to randomize lfsr_random_soak_seq")

    `uvm_info(get_type_name(),
      $sformatf("Configured soak test: num_phases=%0d allow_bug_injections=%0b",
        soak_seq.num_phases, soak_seq.allow_bug_injections),
      UVM_LOW)
  endfunction
endclass

`endif // LFSR_RANDOM_SOAK_TEST_SVH
