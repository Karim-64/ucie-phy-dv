`ifndef DEMAPPER_MBRX_MB_SEQUENCE_ITEM_SVH
`define DEMAPPER_MBRX_MB_SEQUENCE_ITEM_SVH

class Demapper_MBRX_MB_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(Demapper_MBRX_MB_sequence_item)

  // Stimulus fields (driven to the MB interface)
  rand logic r_rst_n;
  rand logic [W_D_SIZE-1:0] ip_bytes;
  rand logic valid_detected;
  rand logic width_degrade_update;
  rand logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade;
  rand logic valid_frame_err;
  rand logic dete_succ;
  rand logic deser_done;
  rand LTSM_states ltsm_state;

  // Response fields (sampled from the MB interface)
  logic o_full;

  function new(string name = "Demapper_MBRX_MB_sequence_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("Demapper_MBRX_MB_seq_item: r_rst_n=%0b ip_bytes=0x%0h valid_detected=%0b width_degrade=0x%0h valid_frame_err=%0b dete_succ=%0b deser_done=%0b ltsm_state=0x%0h o_full=%0b",
      r_rst_n, ip_bytes, valid_detected, width_degrade, valid_frame_err, dete_succ, deser_done, ltsm_state, o_full);
  endfunction
endclass

`endif // DEMAPPER_MBRX_MB_SEQUENCE_ITEM_SVH
