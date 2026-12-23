`ifndef SBTX_TOP_SBRX_SBINIT_SEQUENCE_ITEM_SVH
`define SBTX_TOP_SBRX_SBINIT_SEQUENCE_ITEM_SVH

class sbtx_top_sbrx_sbinit_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(sbtx_top_sbrx_sbinit_sequence_item)

  // Stimulus fields (driven to the sbrx_sbinit interface)
  rand logic SB_RST_n;
  rand logic Pattern_Detected;

  // Response fields (sampled from the sbrx_sbinit interface)
  logic Pattern_Done;

  function new(string name = "sbtx_top_sbrx_sbinit_sequence_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("sbtx_top_sbrx_sbinit_seq_item: SB_RST_n=%0b Pattern_Detected=%0b Pattern_Done=%0b",
      SB_RST_n, Pattern_Detected, Pattern_Done);
  endfunction
endclass

`endif // SBTX_TOP_SBRX_SBINIT_SEQUENCE_ITEM_SVH
