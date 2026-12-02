`ifndef VALID_CHECKER_MBRX_VC_RST_SEQ_SVH
`define VALID_CHECKER_MBRX_VC_RST_SEQ_SVH

class valid_checker_mbrx_VC_rst_seq extends valid_checker_mbrx_VC_base_seq;
  `uvm_object_utils(valid_checker_mbrx_VC_rst_seq)
  `uvm_declare_p_sequencer(valid_checker_mbrx_VC_sequencer)

  function new(string name = "valid_checker_mbrx_VC_rst_seq");
    super.new(name);
  endfunction

  task body();
    `uvm_info(get_type_name(), "Async RST_n pulse (does not visit _RESET)", UVM_LOW)
    assert_rst(3);
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VC_RST_SEQ_SVH