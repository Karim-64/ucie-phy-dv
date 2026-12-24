`ifndef DATA_SYNC_RA_MBRX_SEQUENCE_ITEM_SVH
`define DATA_SYNC_RA_MBRX_SEQUENCE_ITEM_SVH

class data_sync_ra_mbrx_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(data_sync_ra_mbrx_sequence_item)

  typedef enum bit {FAST_DOM, SLOW_DOM} sync_domain_e;

  typedef enum bit [1:0] {
    OP_RESET,       // Assert active-low reset for N cycles
    OP_DRIVE_REQ,   // Valid request (Req_Src=1), optional fast_data mutation 
    OP_BUSY_GLITCH, // Pulse Req_Src while a transfer is already in flight (ignored)
    OP_WAIT_CYCLES  // Hold Req_Src=0 for N fast_clk cycles 
  } sync_op_kind_e;

  rand sync_domain_e  domain;
  rand sync_op_kind_e op_kind;
  rand int            num_cycles; // Duration for reset hold, request pulse, or return-ack wait

  rand bit               mutate_after_capture; // Proves internal data_latch holds captured word
  rand logic [WIDTH-1:0] mutated_fast_data;

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic fast_reset;
  rand logic slow_reset;
  rand logic Req_Src;
  rand logic [WIDTH-1:0] fast_data;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic Req_Syn;
  logic [WIDTH-1:0] slow_data;


  constraint c_valid_defaults {
    soft fast_reset == 1'b1;
    soft slow_reset == 1'b1;
    soft op_kind    == OP_DRIVE_REQ;
    soft num_cycles == 1;
    if (mutate_after_capture) {
      mutated_fast_data != fast_data;
    }
  }

  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "data_sync_ra_mbrx_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("data_sync_ra_mbrx_seq_item: fast_reset=%0b slow_reset=%0b Req_Src=%0b fast_data=0x%0h Req_Syn=%0b slow_data=0x%0h", fast_reset, slow_reset, Req_Src, fast_data, Req_Syn, slow_data);
  endfunction



endclass


`endif // DATA_SYNC_RA_MBRX_SEQUENCE_ITEM_SVH
