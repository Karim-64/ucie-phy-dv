`ifndef ASYNC_FIFO_MBTX_SEQUENCE_ITEM_SVH
`define ASYNC_FIFO_MBTX_SEQUENCE_ITEM_SVH

//=============================================================================
// async_fifo_mbtx_sequence_item
// Transaction used by both the write (lclk) and read (MB_CLK) agents.
//=============================================================================
class async_fifo_mbtx_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(async_fifo_mbtx_sequence_item)

  //------------------------------------------------------------------
  // Stimulus fields (driven to the DUT)
  //------------------------------------------------------------------
  rand logic                        lclk_RST;   // write-domain active-low reset
  rand logic                        rst_n;      // read-domain  active-low reset
  rand logic                        lp_valid;
  rand logic                        lp_irdy;
  rand logic                        wr_en;
  rand async_fifo_mbtx_word_t       lp_data;
  rand logic                        RD_EN;

  //------------------------------------------------------------------
  // Response fields (sampled from the DUT)
  //------------------------------------------------------------------
  async_fifo_mbtx_word_t            lp_data_Synch;
  logic                             FULL;
  logic                             EMPTY;

  function new(string name = "async_fifo_mbtx_sequence_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf(
      "async_fifo_mbtx_seq_item: lclk_RST=%0b rst_n=%0b lp_valid=%0b lp_irdy=%0b wr_en=%0b lp_data=0x%0h RD_EN=%0b lp_data_Synch=0x%0h FULL=%0b EMPTY=%0b",
      lclk_RST, rst_n, lp_valid, lp_irdy, wr_en, lp_data,
      RD_EN, lp_data_Synch, FULL, EMPTY);
  endfunction

endclass

`endif // ASYNC_FIFO_MBTX_SEQUENCE_ITEM_SVH
