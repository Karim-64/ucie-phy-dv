`ifndef DECODER_SBTX_DEMUX_SEQUENCE_ITEM_SVH
`define DECODER_SBTX_DEMUX_SEQUENCE_ITEM_SVH

class Decoder_SBTX_demux_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(Decoder_SBTX_demux_sequence_item)

  // Response fields (sampled from the demux interface)
  logic [1:0] sel;
  logic [2*NC-1:0] output_message;
  logic [2*NC-1:0] dout0;
  logic credit;

  function new(string name = "Decoder_SBTX_demux_sequence_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("Decoder_SBTX_demux_seq_item: sel=0x%0h output_message=0x%0h dout0=0x%0h credit=%0b",
      sel, output_message, dout0, credit);
  endfunction
endclass

`endif // DECODER_SBTX_DEMUX_SEQUENCE_ITEM_SVH
