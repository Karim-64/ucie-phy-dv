`ifndef SBTX_TOP_SB_SERIAL_SEQUENCE_ITEM_SVH
`define SBTX_TOP_SB_SERIAL_SEQUENCE_ITEM_SVH

class sbtx_top_sb_serial_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(sbtx_top_sb_serial_sequence_item)

  // Response fields (sampled from the sb_serial interface)
  logic [DATA_WIDTH-1:0] data;
  logic SBTX_CLK;
  logic SBTX_DATA;

  function new(string name = "sbtx_top_sb_serial_sequence_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("sbtx_top_sb_serial_seq_item: data=0x%016h SBTX_CLK=%0b SBTX_DATA=%0b",
      data, SBTX_CLK, SBTX_DATA);
  endfunction
endclass

`endif // SBTX_TOP_SB_SERIAL_SEQUENCE_ITEM_SVH
