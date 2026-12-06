`ifndef PRIORITYREGISTERBLOCK_SBRX_DATA_INTEGRITY_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_DATA_INTEGRITY_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_data_integrity_sequence extends PriorityRegisterBlock_SBRX_base_sequence;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_data_integrity_sequence)

  function new(string name = "PriorityRegisterBlock_SBRX_data_integrity_sequence");
    super.new(name);
  endfunction

  virtual task body();
    logic [63:0] pat;
    logic [2:0]  empty_mask;

    repeat(2) send_direct_item(1'b0);

    // PR06_TC01
    repeat(300) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.order_integrity.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR06_TC02
    repeat(300) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.pattern_integrity.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(2) send_direct_item(1'b0);
    // walk trough sources
    for (int s = 0; s < 3; s++) begin
      empty_mask = ~(3'b001 << s);
      // walking 1 or 0
      for (int inv = 0; inv < 2; inv++) begin
        for (int b = 0; b < 64; b++) begin
          pat = inv ? ~(64'h1 << b) : (64'h1 << b);
          req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
          req.constraint_mode(0);
          if (!req.randomize() with {
            sys_rst == 1'b1; active_flag == 1'b1; lp_clk_ack == 1'b0; avail_credit == 1'b1;
            {sync_fifo_empty, completion_pkt_empty, request_pkt_empty} == empty_mask;
            sync_fifo_data[63:0] == pat; completion_pkt_data[63:0] == pat; request_pkt_data[63:0] == pat;
          })
              `uvm_error("SEQ", "Randomization failed")
          push_item(req);
          {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
          repeat(3) push_item(req);
        end
      end
    end

    repeat(2) send_direct_item(1'b0);

    // PR06_TC03
    repeat(300) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.boundary_edges_integrity.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(300) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.halfword_boundary_integrity.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end
    repeat(3) send_direct_item(.sys_rst(1'b1));
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_DATA_INTEGRITY_SEQUENCE_SVH
