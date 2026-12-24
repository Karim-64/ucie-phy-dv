`ifndef DEMAPPER_MBRX_LCLK_HOLD_RST_SEQ_SVH
`define DEMAPPER_MBRX_LCLK_HOLD_RST_SEQ_SVH

class Demapper_MBRX_LCLK_hold_rst_seq extends Demapper_MBRX_LCLK_base_seq;
  `uvm_object_utils(Demapper_MBRX_LCLK_hold_rst_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_LCLK_sequencer)

  function new(string name = "Demapper_MBRX_LCLK_hold_rst_seq");
    super.new(name);
  endfunction

  virtual task body();
    drive_lclk_item(.l_rst_n(1'b1));
  endtask
endclass

`endif // DEMAPPER_MBRX_LCLK_HOLD_RST_SEQ_SVH
