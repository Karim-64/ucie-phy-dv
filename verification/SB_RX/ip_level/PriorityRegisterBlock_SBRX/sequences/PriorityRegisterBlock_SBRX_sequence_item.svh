`ifndef PRIORITYREGISTERBLOCK_SBRX_SEQUENCE_ITEM_SVH
`define PRIORITYREGISTERBLOCK_SBRX_SEQUENCE_ITEM_SVH

class PriorityRegisterBlock_SBRX_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic sys_rst;
  rand logic [(DATA_WIDTH+1)-1:0] completion_pkt_data;
  rand logic [(DATA_WIDTH+1)-1:0] sync_fifo_data;
  rand logic [(DATA_WIDTH+1)-1:0] request_pkt_data;
  rand logic completion_pkt_empty;
  rand logic sync_fifo_empty;
  rand logic request_pkt_empty;
  rand logic active_flag;
  rand logic avail_credit;
  rand logic lp_clk_ack;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic [CHUNK_WIDTH-1:0] pl_cfg;
  logic pl_cfg_vld;
  logic completion_rd_en;
  logic sync_rd_en;
  logic request_rd_en;
  logic credit_decr;
  logic clk_hs_start;
  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "PriorityRegisterBlock_SBRX_sequence_item");
    super.new(name);
  endfunction

  constraint test_packets{
    sync_fifo_data[63:32]      != sync_fifo_data[31:0];
    sync_fifo_data[63:32]      != 32'h0;
    sync_fifo_data[31:0]       != 32'h0;
    completion_pkt_data[63:32] != completion_pkt_data[31:0];
    completion_pkt_data[63:32] != 32'h0;
    completion_pkt_data[31:0]  != 32'h0;
    request_pkt_data[63:32]    != request_pkt_data[31:0];
    request_pkt_data[63:32]    != 32'h0;
    request_pkt_data[31:0]     != 32'h0;
  }

  constraint test_packets_with_zeros{
    sync_fifo_data[63:32]      != sync_fifo_data[31:0];
    completion_pkt_data[63:32] != completion_pkt_data[31:0];
    request_pkt_data[63:32]    != request_pkt_data[31:0];
  }

  //================================================================================================== 
  //                                     Rest Constraints
  //================================================================================================== 
  
  constraint reset_with_non_empty_randomize{
    sys_rst == 0;
    lp_clk_ack == 1'b0;

    (sync_fifo_empty == 1'b0) || (completion_pkt_empty == 1'b0) || (request_pkt_empty == 1'b0);

    active_flag dist {1'b1 := 50, 1'b0 := 50};
    avail_credit dist {1'b1 := 50, 1'b0 := 50};
  }

  constraint only_one_arbitration_source {
    soft sys_rst      == 1'b1;
    soft active_flag  == 1'b1;
    soft lp_clk_ack   == 1'b0;
    avail_credit == 1'b1;

    {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {3'b110,3'b101,3'b011};
  }

  constraint available_test_packets{
    soft sys_rst      == 1'b1;
    soft active_flag  == 1'b1;
    soft lp_clk_ack   == 1'b0;
    soft avail_credit == 1'b1;
    
    sync_fifo_data[63:32]      != sync_fifo_data[31:0];
    sync_fifo_data[63:32]      != 32'h0;
    sync_fifo_data[31:0]       != 32'h0;
    completion_pkt_data[63:32] != completion_pkt_data[31:0];
    completion_pkt_data[63:32] != 32'h0;
    completion_pkt_data[31:0]  != 32'h0;
    request_pkt_data[63:32]    != request_pkt_data[31:0];
    request_pkt_data[63:32]    != 32'h0;
    request_pkt_data[31:0]     != 32'h0;
  }



  constraint weighted_randomize{
    active_flag  == 1'b1;
    lp_clk_ack   == 1'b0;
    avail_credit dist {1'b1 := 70 , 1'b0 :=30};

    sys_rst dist {1'b1 := 80, 1'b0 := 20};

    sync_fifo_empty      dist {1'b0 := 35, 1'b1 := 65};
    completion_pkt_empty dist {1'b0 := 50, 1'b1 := 50};
    request_pkt_empty    dist {1'b0 := 70, 1'b1 := 30};
  }

  constraint clk_hs_eligible_traffic {
    ((sync_fifo_empty == 1'b0 || request_pkt_empty == 1'b0) && (avail_credit == 1'b1)) ||
    (completion_pkt_empty == 1'b0);

    sync_fifo_empty      dist {1'b0 := 35, 1'b1 := 65};
    completion_pkt_empty dist {1'b0 := 50, 1'b1 := 50};
    request_pkt_empty    dist {1'b0 := 70, 1'b1 := 30};
    avail_credit         dist {1'b1 := 80, 1'b0 := 20};
  }

  constraint reset_exit_loaded_queues {
    (sync_fifo_empty == 1'b0) || (completion_pkt_empty == 1'b0) || (request_pkt_empty == 1'b0);

    sync_fifo_empty      dist {1'b0 := 40, 1'b1 := 60};
    completion_pkt_empty dist {1'b0 := 50, 1'b1 := 50};
    request_pkt_empty    dist {1'b0 := 70, 1'b1 := 30};

    avail_credit dist {1'b1 := 70, 1'b0 := 30};
    active_flag  dist {1'b1 := 60, 1'b0 := 40};
    lp_clk_ack   == 1'b0;
  }

  constraint min_pulse_reset_traffic {
    active_flag == 1'b1;
    lp_clk_ack  == 1'b0;

    avail_credit dist {1'b1 := 85, 1'b0 := 15};
    ((sync_fifo_empty == 1'b0 || request_pkt_empty == 1'b0) && (avail_credit == 1'b1)) ||
    (completion_pkt_empty == 1'b0);

    sync_fifo_empty      dist {1'b0 := 60, 1'b1 := 40};
    completion_pkt_empty dist {1'b0 := 50, 1'b1 := 50};
    request_pkt_empty    dist {1'b0 := 40, 1'b1 := 60};
  }

  //================================================================================================== 
  //                                 Source Availability Constraints
  //================================================================================================== 

  constraint single_src_eligibility{
    sys_rst     == 1'b1;
    active_flag == 1'b1;
    lp_clk_ack  == 1'b0;
    avail_credit dist {1'b1 := 85, 1'b0 := 15};

    {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {3'b110,3'b101,3'b011};

    ((sync_fifo_empty == 1'b0 || request_pkt_empty == 1'b0) && (avail_credit == 1'b1)) ||
    (completion_pkt_empty == 1'b0);
  }


  constraint full_randomize_reading{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    active_flag  == 1'b1;
    avail_credit dist {1'b1 := 85, 1'b0 := 15};

    {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {[3'b000 : 3'b111]};
    
  }

    //================================================================================================== 
  //                                 Arbitration and Priority Resolution
  //================================================================================================== 

  constraint three_way_arb_eligibility{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    soft avail_credit == 1'b1;
    active_flag  == 1'b1;

    soft sync_fifo_empty == 1'b0;
    soft completion_pkt_empty == 1'b0;
    soft request_pkt_empty == 1'b0;
  }

  constraint two_way_arb_eligibility{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    active_flag  == 1'b1;
    avail_credit dist {1'b1 := 60, 1'b0 := 40};

    {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {3'b001,3'b010,3'b100};
  }

  constraint two_lowest_priority_eligibility{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    avail_credit == 1'b1;
    active_flag  == 1'b1;

    {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {3'b101,3'b110};
  }

  constraint highest_priority_eligibility{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    avail_credit == 1'b1;
    active_flag  == 1'b1;

    {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {3'b000,3'b001,3'b010,3'b011,3'b100,3'b101};
  }

  constraint priority_with_credits{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    active_flag  == 1'b1;
    soft avail_credit == 1'b1;

    {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {3'b000,3'b001,3'b100};
  }

  //==================================================================================================
  //                               Credit Qualification and Accounting
  //==================================================================================================
  constraint credit_eligibility{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    active_flag  == 1'b1;
    avail_credit dist {1'b1 := 40, 1'b0 := 60};

    {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {[3'b000 : 3'b111]};
  }

  constraint only_completion_eligibility{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    active_flag  == 1'b1;
    avail_credit dist {1'b1 := 50, 1'b0 := 50};
    completion_pkt_data[64] dist {1'b1 := 50, 1'b0 := 50};

    {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {3'b000, 3'b001, 3'b100,3'b101};
  }

  constraint identical_payload_diff_bit64{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    active_flag  == 1'b1;
    avail_credit == 1'b1;
    completion_pkt_data[64] dist {1'b1 := 50, 1'b0 := 50};
    sync_fifo_data[64]      dist {1'b1 := 50, 1'b0 := 50};
    request_pkt_data[64]    dist {1'b1 := 50, 1'b0 := 50};
    completion_pkt_data[63:0] == sync_fifo_data[63:0];
    completion_pkt_data[63:0] == request_pkt_data[63:0];

    {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {[3'b000 : 3'b110]};
  }

  //==================================================================================================
  //                               Data Integrity and Chunk Formatting
  //==================================================================================================

  constraint order_integrity{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    active_flag  == 1'b1;
    avail_credit == 1'b1;
    sync_fifo_data[63:32]      != sync_fifo_data[31:0];
    completion_pkt_data[63:32] != completion_pkt_data[31:0];
    request_pkt_data[63:32]    != request_pkt_data[31:0];
    sync_fifo_data[64] dist {1'b1 := 50 , 1'b0 := 50};
    completion_pkt_data[64] dist {1'b1 := 50 , 1'b0 := 50};
    request_pkt_data[64] dist {1'b1 := 50 , 1'b0 := 50};
  }

  constraint pattern_integrity{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    active_flag  == 1'b1;
    avail_credit == 1'b1;
    sync_fifo_data[63:0]      dist {64'h0123_4567_89AB_CDEF := 20 , 64'h0000_0000_0000_0000 := 20,  64'hFFFF_FFFF_FFFF_FFFF := 20 , 64'hAAAA_AAAA_AAAA_AAAA := 20 , 64'h5555_5555_5555_5555 := 20 };
    completion_pkt_data[63:0] dist {64'h0123_4567_89AB_CDEF := 20 , 64'h0000_0000_0000_0000 := 20,  64'hFFFF_FFFF_FFFF_FFFF := 20 , 64'hAAAA_AAAA_AAAA_AAAA := 20 , 64'h5555_5555_5555_5555 := 20 };
    request_pkt_data[63:0]    dist {64'h0123_4567_89AB_CDEF := 20 , 64'h0000_0000_0000_0000 := 20,  64'hFFFF_FFFF_FFFF_FFFF := 20 , 64'hAAAA_AAAA_AAAA_AAAA := 20 , 64'h5555_5555_5555_5555 := 20 };

    sync_fifo_data[64] dist {1'b1 := 50 , 1'b0 := 50};
    completion_pkt_data[64] dist {1'b1 := 50 , 1'b0 := 50};
    request_pkt_data[64] dist {1'b1 := 50 , 1'b0 := 50};
  }

  constraint boundary_edges_integrity{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    active_flag  == 1'b1;
    avail_credit == 1'b1;

    {sync_fifo_empty, completion_pkt_empty, request_pkt_empty} inside {[3'b000 : 3'b110]};

    sync_fifo_data[63:0]      inside {64'h0000_0000_0000_0001, 64'h0000_0000_8000_0000, 64'h0000_0001_0000_0000, 64'h8000_0000_0000_0000, 64'h7FFF_FFFF_FFFF_FFFF, 64'h0000_0001_8000_0000, 64'hFFFF_FFFE_7FFF_FFFF, 64'h0000_0000_FFFF_FFFF, 64'hFFFF_FFFF_0000_0000};
    completion_pkt_data[63:0] inside {64'h0000_0000_0000_0001, 64'h0000_0000_8000_0000, 64'h0000_0001_0000_0000, 64'h8000_0000_0000_0000, 64'h7FFF_FFFF_FFFF_FFFF, 64'h0000_0001_8000_0000, 64'hFFFF_FFFE_7FFF_FFFF, 64'h0000_0000_FFFF_FFFF, 64'hFFFF_FFFF_0000_0000};
    request_pkt_data[63:0]    inside {64'h0000_0000_0000_0001, 64'h0000_0000_8000_0000, 64'h0000_0001_0000_0000, 64'h8000_0000_0000_0000, 64'h7FFF_FFFF_FFFF_FFFF, 64'h0000_0001_8000_0000, 64'hFFFF_FFFE_7FFF_FFFF, 64'h0000_0000_FFFF_FFFF, 64'hFFFF_FFFF_0000_0000};

    sync_fifo_data[64]      dist {1'b1 := 50, 1'b0 := 50};
    completion_pkt_data[64] dist {1'b1 := 50, 1'b0 := 50};
    request_pkt_data[64]    dist {1'b1 := 50, 1'b0 := 50};
  }

  constraint halfword_boundary_integrity{
    sys_rst      == 1'b1;
    lp_clk_ack   == 1'b0;
    active_flag  == 1'b1;
    avail_credit == 1'b1;

    {sync_fifo_empty, completion_pkt_empty, request_pkt_empty} inside {[3'b000 : 3'b110]};

    (sync_fifo_data[63:32]      == sync_fifo_data[31:0])      || (sync_fifo_data[63:32]      == ~sync_fifo_data[31:0]);
    (completion_pkt_data[63:32] == completion_pkt_data[31:0]) || (completion_pkt_data[63:32] == ~completion_pkt_data[31:0]);
    (request_pkt_data[63:32]    == request_pkt_data[31:0])    || (request_pkt_data[63:32]    == ~request_pkt_data[31:0]);

    sync_fifo_data[64]      dist {1'b1 := 50, 1'b0 := 50};
    completion_pkt_data[64] dist {1'b1 := 50, 1'b0 := 50};
    request_pkt_data[64]    dist {1'b1 := 50, 1'b0 := 50};
  }

  //==================================================================================================
  //                               Long-Run Stability and Stress Testing
  //==================================================================================================

  constraint high_volume_mixed_stress{
    sys_rst      == 1'b1;
    active_flag  == 1'b1;
    lp_clk_ack   == 1'b0;
    soft avail_credit dist {1'b1 := 85, 1'b0 := 15};

    {sync_fifo_empty, completion_pkt_empty, request_pkt_empty} dist {
      3'b000            := 30,
      [3'b001 : 3'b110] :/ 60,
      3'b111            := 10
    };

    sync_fifo_data[64]      dist {1'b1 := 50, 1'b0 := 50};
    completion_pkt_data[64] dist {1'b1 := 50, 1'b0 := 50};
    request_pkt_data[64]    dist {1'b1 := 50, 1'b0 := 50};
  }



  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("PriorityRegisterBlock_SBRX_seq_item: sys_rst=%0b completion_pkt_data=0x%0h sync_fifo_data=0x%0h request_pkt_data=0x%0h completion_pkt_empty=%0b sync_fifo_empty=%0b request_pkt_empty=%0b active_flag=%0b avail_credit=%0b lp_clk_ack=%0b pl_cfg=0x%0h pl_cfg_vld=%0b completion_rd_en=%0b sync_rd_en=%0b request_rd_en=%0b credit_decr=%0b clk_hs_start=%0b",
      sys_rst, completion_pkt_data, sync_fifo_data, request_pkt_data, completion_pkt_empty, sync_fifo_empty, request_pkt_empty, active_flag, avail_credit, lp_clk_ack, pl_cfg, pl_cfg_vld, completion_rd_en, sync_rd_en, request_rd_en, credit_decr, clk_hs_start);
  endfunction

endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_SEQUENCE_ITEM_SVH
