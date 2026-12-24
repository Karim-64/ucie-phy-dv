`ifndef DEMAPPER_MBRX_LCLK_BASE_SEQ_SVH
`define DEMAPPER_MBRX_LCLK_BASE_SEQ_SVH

class Demapper_MBRX_LCLK_base_seq extends uvm_sequence#(Demapper_MBRX_LCLK_sequence_item);
  `uvm_object_utils(Demapper_MBRX_LCLK_base_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_LCLK_sequencer)

  function new(string name = "Demapper_MBRX_LCLK_base_seq");
    super.new(name);
  endfunction

  virtual task drive_lclk_item(logic l_rst_n = 1'b1);
    Demapper_MBRX_LCLK_sequence_item l_item;
    l_item = Demapper_MBRX_LCLK_sequence_item::type_id::create("l_item");

    start_item(l_item);
    l_item.l_rst_n = l_rst_n;
    finish_item(l_item);

    p_sequencer.seqr_aport.write(l_item);
  endtask

  virtual task apply_reset(int cycles = 2);
    repeat (cycles)
      drive_lclk_item(.l_rst_n(1'b0));
    drive_lclk_item(.l_rst_n(1'b1));
  endtask

  virtual task body();
  endtask
endclass

`endif // DEMAPPER_MBRX_LCLK_BASE_SEQ_SVH
