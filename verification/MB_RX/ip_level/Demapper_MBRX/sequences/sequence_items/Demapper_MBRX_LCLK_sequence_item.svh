`ifndef DEMAPPER_MBRX_LCLK_SEQUENCE_ITEM_SVH
`define DEMAPPER_MBRX_LCLK_SEQUENCE_ITEM_SVH

class Demapper_MBRX_LCLK_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(Demapper_MBRX_LCLK_sequence_item)

  // Stimulus fields (driven to the LCLK interface)
  rand logic l_rst_n;

  // Response fields (sampled from the LCLK interface)
  logic mb_rx_done;
  logic [R_D_SIZE_Bytes-1:0][7:0] pl_data;
  logic pl_valid;
  logic pl_error;
  logic o_empty;

  function new(string name = "Demapper_MBRX_LCLK_sequence_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("Demapper_MBRX_LCLK_seq_item: l_rst_n=%0b mb_rx_done=%0b pl_data=0x%0h pl_valid=%0b pl_error=%0b o_empty=%0b",
     l_rst_n, mb_rx_done, pl_data, pl_valid, pl_error, o_empty);
  endfunction
endclass

`endif // DEMAPPER_MBRX_LCLK_SEQUENCE_ITEM_SVH
