`ifndef PRIORITYREGISTERBLOCK_SBRX_STRESS_TEST_SVH
`define PRIORITYREGISTERBLOCK_SBRX_STRESS_TEST_SVH

class PriorityRegisterBlock_SBRX_stress_test extends PriorityRegisterBlock_SBRX_base_test;
  `uvm_component_utils(PriorityRegisterBlock_SBRX_stress_test)

  PriorityRegisterBlock_SBRX_stress_sequence seq;

  function new(string name = "PriorityRegisterBlock_SBRX_stress_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seq = PriorityRegisterBlock_SBRX_stress_sequence::type_id::create("seq");
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_STRESS_TEST_SVH
