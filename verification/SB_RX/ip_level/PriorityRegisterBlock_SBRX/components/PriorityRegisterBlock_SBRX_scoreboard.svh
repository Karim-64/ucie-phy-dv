`ifndef PRIORITYREGISTERBLOCK_SBRX_SCOREBOARD_SVH
`define PRIORITYREGISTERBLOCK_SBRX_SCOREBOARD_SVH

class PriorityRegisterBlock_SBRX_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(PriorityRegisterBlock_SBRX_scoreboard)
  uvm_analysis_export #(PriorityRegisterBlock_SBRX_sequence_item) exp;
  uvm_tlm_analysis_fifo #(PriorityRegisterBlock_SBRX_sequence_item) fifo;

  // TODO: Add variables for reference model and checking here
  // Reference model variables
  protected int unsigned total_transactions;
  protected int unsigned match_count;
  protected int unsigned mismatch_count;

  // Reference model state and expected outputs
  logic [CHUNK_WIDTH-1:0] pl_cfg;
  logic pl_cfg_vld;
  logic completion_rd_en;
  logic sync_rd_en;
  logic request_rd_en;
  logic credit_decr;
  logic clk_hs_start;
  logic [CHUNK_WIDTH-1:0] upper_data;
  logic upper_flag;
  logic sync_data_valid;
  logic completion_data_valid;
  logic request_data_valid;
  logic sync_valid;
  logic completion_valid;
  logic request_valid;
  logic ready_to_arbiture;


  function new(string name = "PriorityRegisterBlock_SBRX_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    total_transactions   = 0;
    match_count          = 0;
    mismatch_count       = 0;

    pl_cfg                  = '0;
    pl_cfg_vld              = 1'b0;
    completion_rd_en        = 1'b0;
    sync_rd_en              = 1'b0;
    request_rd_en           = 1'b0;
    credit_decr             = 1'b0;
    clk_hs_start            = 1'b0;
    upper_data              = '0;
    upper_flag              = 1'b0;
    sync_data_valid         = 1'b0;
    completion_data_valid   = 1'b0;
    request_data_valid      = 1'b0;
    sync_valid              = 1'b0;
    completion_valid        = 1'b0;
    request_valid           = 1'b0;
    ready_to_arbiture       = 1'b1;
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // TODO: Instantiate components if needed
    exp     = new("exp", this);
    fifo    = new("fifo", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    // TODO: Add connection logic if needed
    exp.connect(fifo.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    PriorityRegisterBlock_SBRX_sequence_item t;
    super.run_phase(phase);
    forever begin
      fifo.get(t);
      do_check(t);
      evaluate(t);
      total_transactions++;
    end
  endtask

  function void do_check(PriorityRegisterBlock_SBRX_sequence_item t);
    if (t.sys_rst !== 1'b1) begin
      pl_cfg                 = '0;
      pl_cfg_vld             = 1'b0;
      completion_rd_en       = 1'b0;
      sync_rd_en             = 1'b0;
      request_rd_en          = 1'b0;
      credit_decr            = 1'b0;
      clk_hs_start           = 1'b0;  

      upper_data              = '0;
      upper_flag              = 1'b0;
      sync_data_valid         = 1'b0;
      completion_data_valid   = 1'b0;
      request_data_valid      = 1'b0;
      sync_valid              = 1'b0;
      completion_valid        = 1'b0;
      request_valid           = 1'b0;
      ready_to_arbiture       = 1'b1;
    end

    if(t.pl_cfg != pl_cfg || t.pl_cfg_vld != pl_cfg_vld || t.completion_rd_en != completion_rd_en || t.sync_rd_en != sync_rd_en || t.request_rd_en != request_rd_en || t.credit_decr != credit_decr || t.clk_hs_start != clk_hs_start) begin
      mismatch_count++;
        `uvm_error("PriorityRegisterBlock_SBRX_SCB", $sformatf("Mismatch detected: \nExpected : pl_cfg= %x , pl_cfg_vld= %b , completion_rd_en= %b , sync_rd_en= %b , request_rd_en= %b , credit_decr= %b , clk_hs_start= %b \nActual : pl_cfg= %x , pl_cfg_vld= %b , completion_rd_en= %b , sync_rd_en= %b , request_rd_en= %b , credit_decr= %b , clk_hs_start= %b", pl_cfg, pl_cfg_vld, completion_rd_en, sync_rd_en, request_rd_en, credit_decr, clk_hs_start, t.pl_cfg, t.pl_cfg_vld, t.completion_rd_en, t.sync_rd_en, t.request_rd_en, t.credit_decr, t.clk_hs_start));
    end
    else begin
      match_count++;
    end
  endfunction

  function void evaluate(PriorityRegisterBlock_SBRX_sequence_item t);
    if (t.sys_rst !== 1'b1) return;
    
    if(upper_flag) begin
      pl_cfg      = upper_data;
      pl_cfg_vld  = 1;
      credit_decr = 1'b0;
      upper_flag  = 0;
    end
    else if(sync_data_valid) begin
      pl_cfg = t.sync_fifo_data[CHUNK_WIDTH-1:0];
      upper_data = t.sync_fifo_data[DATA_WIDTH-1:CHUNK_WIDTH];
      pl_cfg_vld  = 1;
      credit_decr =  t.sync_fifo_data[DATA_WIDTH];
      upper_flag = 1;
      sync_data_valid = 1'b0;
    end
    else if(completion_data_valid) begin
      pl_cfg = t.completion_pkt_data[CHUNK_WIDTH-1:0];
      upper_data = t.completion_pkt_data[DATA_WIDTH-1:CHUNK_WIDTH];
      pl_cfg_vld  = 1;
      credit_decr =  0;
      upper_flag = 1;
      completion_data_valid = 1'b0;
    end
    else if(request_data_valid) begin
      pl_cfg = t.request_pkt_data[CHUNK_WIDTH-1:0];
      upper_data = t.request_pkt_data[DATA_WIDTH-1:CHUNK_WIDTH];
      pl_cfg_vld  = 1;
      credit_decr =  t.request_pkt_data[DATA_WIDTH];
      upper_flag = 1;
      request_data_valid = 1'b0;
    end
    else begin
      pl_cfg = 0;
      upper_data = 0;
      pl_cfg_vld  = 0;
      credit_decr = 0;
      upper_flag = 0;
    end
    
    if(ready_to_arbiture) begin
      if(!t.sync_fifo_empty && t.avail_credit) begin
        {sync_rd_en,completion_rd_en,request_rd_en} = 3'b100;
        ready_to_arbiture      = 1'b0;
      end
      else if(!t.completion_pkt_empty) begin
        {sync_rd_en,completion_rd_en,request_rd_en} = 3'b010;
        ready_to_arbiture      = 1'b0;
      end
      else if(!t.request_pkt_empty && t.avail_credit) begin
        {sync_rd_en,completion_rd_en,request_rd_en} = 3'b001;
        ready_to_arbiture      = 1'b0;
      end
      else begin
        {sync_rd_en,completion_rd_en,request_rd_en} = 3'b000;
        ready_to_arbiture = 1'b1;
      end
    end
    else begin
      if(t.active_flag || t.lp_clk_ack) begin
        // no handshake is started before
        if(~clk_hs_start) begin
          sync_data_valid       = sync_rd_en;
          completion_data_valid = completion_rd_en;
          request_data_valid    = request_rd_en;
        end
        else begin
          // if there are handshake started the values of *_data_valid stored in *_valid
          // restore it from *_valid because the en signal should be hign for only 1 cycle
          clk_hs_start          = 1'b0;
          sync_data_valid       = sync_valid;
          completion_data_valid = completion_valid;
          request_data_valid    = request_valid;
          sync_valid            = 1'b0;
          completion_valid      = 1'b0;
          request_valid         = 1'b0;
        end
        ready_to_arbiture           = 1'b1;
      end
      else begin
        if(~clk_hs_start) begin
          // store the value of the arbitration
          sync_valid       = sync_rd_en;
          completion_valid = completion_rd_en;
          request_valid    = request_rd_en;
          clk_hs_start     = 1'b1;
        end
      end
      // *_rd_en can only stay 1 for ONE cycle 
      {sync_rd_en,completion_rd_en,request_rd_en} = 3'b000;
    end
    

  endfunction


  function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    `uvm_info("SCB_REPORT", "============================================================", UVM_NONE)
    `uvm_info("SCB_REPORT", "        PriorityRegisterBlock_SBRX SCOREBOARD REPORT        ", UVM_NONE)
    `uvm_info("SCB_REPORT", "============================================================", UVM_NONE)
    `uvm_info("SCB_REPORT", $sformatf(" Total Transactions Received : %0d", total_transactions), UVM_NONE)
    `uvm_info("SCB_REPORT", $sformatf(" Total Matches               : %0d", match_count), UVM_NONE)
    `uvm_info("SCB_REPORT", $sformatf(" Total Mismatches            : %0d", mismatch_count), UVM_NONE)
    `uvm_info("SCB_REPORT", "------------------------------------------------------------", UVM_NONE)

    if (mismatch_count == 0 && total_transactions > 0) begin
      `uvm_info("SCB_REPORT", "        *** [TEST PASSED] ALL CHECKS MATCHED! ***           ", UVM_NONE)
    end else if (total_transactions == 0) begin
      `uvm_warning("SCB_REPORT", "    *** [TEST INCOMPLETE] NO TRANSACTIONS RECEIVED! ***    ")
    end else begin
      `uvm_error("SCB_REPORT", $sformatf("    *** [TEST FAILED] %0d MISMATCHES DETECTED! ***      ", mismatch_count))
    end
    `uvm_info("SCB_REPORT", "============================================================", UVM_NONE)
  endfunction
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_SCOREBOARD_SVH
