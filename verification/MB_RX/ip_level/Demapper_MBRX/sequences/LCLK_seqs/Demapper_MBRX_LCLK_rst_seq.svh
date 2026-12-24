`ifndef DEMAPPER_MBRX_LCLK_RST_SEQ_SVH
`define DEMAPPER_MBRX_LCLK_RST_SEQ_SVH

class Demapper_MBRX_LCLK_rst_seq extends Demapper_MBRX_LCLK_base_seq;
  `uvm_object_utils(Demapper_MBRX_LCLK_rst_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_LCLK_sequencer)

  int unsigned n_cycles = 3;

  function new(string name = "Demapper_MBRX_LCLK_rst_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Start Demapper LCLK rst seq", UVM_LOW)
    apply_reset(n_cycles);
  endtask
endclass

`endif // DEMAPPER_MBRX_LCLK_RST_SEQ_SVH
