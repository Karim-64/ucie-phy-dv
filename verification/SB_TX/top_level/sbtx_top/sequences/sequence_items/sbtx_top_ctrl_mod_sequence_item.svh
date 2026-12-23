`ifndef SBTX_TOP_CTRL_MOD_SEQUENCE_ITEM_SVH
`define SBTX_TOP_CTRL_MOD_SEQUENCE_ITEM_SVH

class sbtx_top_ctrl_mod_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(sbtx_top_ctrl_mod_sequence_item)

  // Stimulus fields (driven to the ctrl_mod interface)
  rand logic RST_n;
  rand logic [2:0] State;
  rand logic Send_Pattern;
  rand logic Progress_Stop;

  // Response fields (sampled from the ctrl_mod interface)
  logic pl_cfg_crd;
  logic UIE;
  logic PHY_Resend_Req;
  logic Pattern_Done_Synch;
  logic Ser_Done;
  logic Comp_Vld;
  logic [DATA_WIDTH-1:0] Completion_Message;

  function new(string name = "sbtx_top_ctrl_mod_sequence_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("sbtx_top_ctrl_mod_seq_item: RST_n=%0b State=0x%0h Send_Pattern=%0b Progress_Stop=%0b pl_cfg_crd=%0b UIE=%0b PHY_Resend_Req=%0b Pattern_Done_Synch=%0b Ser_Done=%0b Comp_Vld=%0b Completion_Message=0x%0h",
      RST_n, State, Send_Pattern, Progress_Stop, pl_cfg_crd, UIE, PHY_Resend_Req, Pattern_Done_Synch, Ser_Done, Comp_Vld, Completion_Message);
  endfunction
endclass

`endif // SBTX_TOP_CTRL_MOD_SEQUENCE_ITEM_SVH
