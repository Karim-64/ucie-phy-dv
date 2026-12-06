`ifndef PRIORITYREGISTERBLOCK_SBRX_SRC_AVAIL_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_SRC_AVAIL_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_src_avail_sequence extends PriorityRegisterBlock_SBRX_base_sequence;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_src_avail_sequence)

  function new(string name = "PriorityRegisterBlock_SBRX_src_avail_sequence");
    super.new(name);
  endfunction

  virtual task body();
    repeat(2) send_direct_item(.sys_rst(1'b0));
    repeat(2) send_direct_item(.sys_rst(1'b1));

    // PR02_TC01
    repeat(500) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      if (!req.randomize() with {
        sys_rst              == 1'b1;
        active_flag          == 1'b1;
        lp_clk_ack           == 1'b0;
        {sync_fifo_empty, completion_pkt_empty, request_pkt_empty} == 3'b000;
        sync_fifo_data[64]   dist {1'b1 := 50, 1'b0 := 50};
        request_pkt_data[64] dist {1'b1 := 50, 1'b0 := 50};
      })
        `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR02_TC02
    repeat(500) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.single_src_eligibility.constraint_mode(1);
      req.test_packets_with_zeros.constraint_mode(1);
      if (!req.randomize())
        `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR02_TC03
    repeat(500) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.full_randomize_reading.constraint_mode(1);
      req.test_packets_with_zeros.constraint_mode(1);
      if (!req.randomize())
        `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_SRC_AVAIL_SEQUENCE_SVH
