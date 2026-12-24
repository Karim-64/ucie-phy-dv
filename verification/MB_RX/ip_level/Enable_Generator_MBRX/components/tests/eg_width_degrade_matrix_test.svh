`ifndef EG_WIDTH_DEGRADE_MATRIX_TEST_SVH
`define EG_WIDTH_DEGRADE_MATRIX_TEST_SVH

class eg_width_degrade_matrix_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_width_degrade_matrix_test)

  function new(string name = "eg_width_degrade_matrix_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_width_degrade_matrix_seq seq = eg_width_degrade_matrix_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_WIDTH_DEGRADE_MATRIX_TEST_SVH
