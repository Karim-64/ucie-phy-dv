`ifndef SBTX_TOP_SBRX_COMP_SEQUENCE_ITEM_SVH
`define SBTX_TOP_SBRX_COMP_SEQUENCE_ITEM_SVH

class sbtx_top_sbrx_comp_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(sbtx_top_sbrx_comp_sequence_item)

  // Response fields (sampled from the sbrx_comp interface)
  logic Comp_Vld;
  logic [DATA_WIDTH-1:0] Completion_Message;

  function new(string name = "sbtx_top_sbrx_comp_sequence_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("sbtx_top_sbrx_comp_seq_item: Comp_Vld=%0b Completion_Message=0x%0h",
      Comp_Vld, Completion_Message);
  endfunction
endclass

`endif // SBTX_TOP_SBRX_COMP_SEQUENCE_ITEM_SVH
