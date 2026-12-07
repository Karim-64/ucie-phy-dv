`ifndef ASYNC_FIFO_SBRX_SEQUENCE_ITEM_SVH
`define ASYNC_FIFO_SBRX_SEQUENCE_ITEM_SVH

class async_fifo_sbrx_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(async_fifo_sbrx_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic sb_sys_rst;
  rand logic sys_rst;
  rand logic async_fifo_wr_en;
  rand logic [DATA_WIDTH-1:0] async_fifo_data_in;
  rand logic i_Data_Marker;
  rand logic i_D2D_PHY_Marker;
  rand logic i_Comp_Marker;
  rand logic async_fifo_rd_en;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic [DATA_WIDTH-1:0] async_fifo_data_out;
  logic o_Data_Marker;
  logic o_D2D_PHY_Marker;
  logic o_Comp_Marker;
  logic async_fifo_full;
  logic async_fifo_empty;
  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "async_fifo_sbrx_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("async_fifo_sbtx_seq_item: w_rstn=%0b r_rstn=%0b w_inc=%0b w_data=0x%0h w_mk=%0b%0b%0b r_inc=%0b r_data=0x%0h r_mk=%0b%0b%0b full=%0b empty=%0b",
       sb_sys_rst, sys_rst, async_fifo_wr_en, async_fifo_data_in,
       i_Data_Marker, i_D2D_PHY_Marker, i_Comp_Marker,
       async_fifo_rd_en, async_fifo_data_out,
       o_Data_Marker, o_D2D_PHY_Marker, o_Comp_Marker,
       async_fifo_full, async_fifo_empty);
  endfunction

endclass

`endif // ASYNC_FIFO_SBRX_SEQUENCE_ITEM_SVH
