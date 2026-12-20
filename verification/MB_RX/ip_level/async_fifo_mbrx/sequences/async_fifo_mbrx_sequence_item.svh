`ifndef ASYNC_FIFO_MBRX_SEQUENCE_ITEM_SVH
`define ASYNC_FIFO_MBRX_SEQUENCE_ITEM_SVH

//=============================================================================
// async_fifo_mbrx_sequence_item
// Transaction used by both the write (i_w_clk) and read (i_r_clk) agents.
//
// Write-side stimulus : i_w_rstn, i_w_inc, i_w_data
// Read-side stimulus  : i_r_rstn, i_r_inc
// Responses           : o_full (write domain), o_r_data/o_empty (read domain)
//=============================================================================
class async_fifo_mbrx_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(async_fifo_mbrx_sequence_item)

  //------------------------------------------------------------------
  // Stimulus fields (driven to the DUT)
  //------------------------------------------------------------------
  rand logic                        i_w_rstn;   // write-domain active-low reset
  rand logic                        i_w_inc;    // write request
  rand async_fifo_mbrx_word_t       i_w_data;   // 128-bit write word
  rand logic                        i_r_rstn;   // read-domain active-low reset
  rand logic                        i_r_inc;    // read/pop request

  //------------------------------------------------------------------
  // Response fields (sampled from the DUT)
  //------------------------------------------------------------------
  async_fifo_mbrx_chunk_t           o_r_data;   // head chunk (64 bytes)
  logic                             o_full;
  logic                             o_empty;

  function new(string name = "async_fifo_mbrx_sequence_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf(
      "async_fifo_mbrx_seq_item: i_w_rstn=%0b i_w_inc=%0b i_w_data=0x%0h | i_r_rstn=%0b i_r_inc=%0b | o_full=%0b o_empty=%0b o_r_data=0x%0h",
      i_w_rstn, i_w_inc, i_w_data, i_r_rstn, i_r_inc,
      o_full, o_empty, o_r_data);
  endfunction

endclass

`endif // ASYNC_FIFO_MBRX_SEQUENCE_ITEM_SVH
