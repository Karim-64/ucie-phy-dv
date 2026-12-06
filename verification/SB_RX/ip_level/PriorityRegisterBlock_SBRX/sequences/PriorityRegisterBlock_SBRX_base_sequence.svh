`ifndef PRIORITYREGISTERBLOCK_SBRX_BASE_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_BASE_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_base_sequence extends uvm_sequence #(PriorityRegisterBlock_SBRX_sequence_item);
  `uvm_object_utils(PriorityRegisterBlock_SBRX_base_sequence)
  `uvm_declare_p_sequencer(PriorityRegisterBlock_SBRX_sequencer)

  PriorityRegisterBlock_SBRX_sequence_item req;

  function new(string name = "PriorityRegisterBlock_SBRX_base_sequence");
    super.new(name);
  endfunction

  virtual task send_direct_item(
    input logic                    sys_rst              = 1'b1,
    input logic [(DATA_WIDTH+1)-1:0] completion_pkt_data = '0,
    input logic [(DATA_WIDTH+1)-1:0] sync_fifo_data      = '0,
    input logic [(DATA_WIDTH+1)-1:0] request_pkt_data    = '0,
    input logic                    completion_pkt_empty = 1'b1,
    input logic                    sync_fifo_empty      = 1'b1,
    input logic                    request_pkt_empty    = 1'b1,
    input logic                    active_flag          = 1'b1,
    input logic                    avail_credit         = 1'b1,
    input logic                    lp_clk_ack           = 1'b0
  );
    req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
    start_item(req);
    req.sys_rst              = sys_rst;
    req.completion_pkt_data  = completion_pkt_data;
    req.sync_fifo_data       = sync_fifo_data;
    req.request_pkt_data     = request_pkt_data;
    req.completion_pkt_empty = completion_pkt_empty;
    req.sync_fifo_empty      = sync_fifo_empty;
    req.request_pkt_empty    = request_pkt_empty;
    req.active_flag          = active_flag;
    req.avail_credit         = avail_credit;
    req.lp_clk_ack           = lp_clk_ack;
    finish_item(req);
    if (p_sequencer != null)
      p_sequencer.seqr_aport.write(req);
  endtask

  virtual task send_random_with_reset(input logic sys_rst = 1'b1);
    req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
    start_item(req);
    if (!req.randomize() with {req.sys_rst == sys_rst;})
        `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    if (p_sequencer != null)
      p_sequencer.seqr_aport.write(req);
  endtask

  virtual task push_item(PriorityRegisterBlock_SBRX_sequence_item item);
    start_item(item);
    finish_item(item);
    if (p_sequencer != null)
      p_sequencer.seqr_aport.write(item);
  endtask


  virtual task body();
    // Base sequence provides shared helper tasks for category sequences
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_BASE_SEQUENCE_SVH
