`ifndef PRIORITYREGISTERBLOCK_SBRX_ERROR_INJ_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_ERROR_INJ_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_error_inj_sequence extends PriorityRegisterBlock_SBRX_base_sequence;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_error_inj_sequence)

  function new(string name = "PriorityRegisterBlock_SBRX_error_inj_sequence");
    super.new(name);
  endfunction

  virtual task body();
    repeat(2) send_direct_item(1'b0);

    // PR10_TC01: X/Z injection on selected and unselected 65-bit data buses + recovery
    repeat(10) begin
      repeat(4) send_direct_item(.sync_fifo_data('x), .completion_pkt_data('z), .request_pkt_data('x), .sync_fifo_empty(1'b0));
      repeat(4) send_direct_item(.sync_fifo_data('z), .completion_pkt_data('x), .request_pkt_data('z), .completion_pkt_empty(1'b0));
      repeat(4) send_direct_item(.sync_fifo_data('x), .completion_pkt_data('x), .request_pkt_data('z), .request_pkt_empty(1'b0));

      repeat(2) send_direct_item(1'b0);
      repeat(4) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        req.constraint_mode(0);
        req.available_test_packets.constraint_mode(1);
        if (!req.randomize() with {{sync_fifo_empty, completion_pkt_empty, request_pkt_empty} != 3'b111;})
            `uvm_error("SEQ", "Randomization failed")
        push_item(req);
      end
    end
    repeat(2) send_direct_item(1'b0);

    // PR10_TC02: Individual X/Z injection on control & reset inputs + recovery
    send_direct_item(.sync_fifo_empty(1'bx));
    send_direct_item(.sync_fifo_empty(1'bz));
    send_direct_item(.completion_pkt_empty(1'bx));
    send_direct_item(.completion_pkt_empty(1'bz));
    send_direct_item(.request_pkt_empty(1'bx));
    send_direct_item(.request_pkt_empty(1'bz));
    send_direct_item(.avail_credit(1'bx), .sync_fifo_empty(1'b0), .request_pkt_empty(1'b0));
    send_direct_item(.avail_credit(1'bz), .sync_fifo_empty(1'b0), .request_pkt_empty(1'b0));
    send_direct_item(.active_flag(1'bx), .lp_clk_ack(1'b0), .sync_fifo_empty(1'b0));
    send_direct_item(.active_flag(1'bz), .lp_clk_ack(1'b0), .sync_fifo_empty(1'b0));
    send_direct_item(.active_flag(1'b0), .lp_clk_ack(1'bx), .sync_fifo_empty(1'b0));
    send_direct_item(.active_flag(1'b0), .lp_clk_ack(1'bz), .sync_fifo_empty(1'b0));
    repeat(2) send_direct_item(1'b0);
    send_direct_item(.sys_rst(1'bx));
    send_direct_item(.sys_rst(1'bz));

    repeat(2) send_direct_item(1'b0);
    repeat(10) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.available_test_packets.constraint_mode(1);
      if (!req.randomize() with {{sync_fifo_empty, completion_pkt_empty, request_pkt_empty} != 3'b111;})
          `uvm_error("SEQ", "Randomization failed")
      push_item(req);
    end
    repeat(2) send_direct_item(1'b0);

    // PR10_TC03: Non-compliant clock handshakes (unsolicited ack, 0-cycle bubble, stalled abort)
    repeat(20) begin
      // Unsolicited lp_clk_ack = 1 while gated without clk_hs_start
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.test_packets.constraint_mode(1);
      if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b1;})
          `uvm_error("SEQ", "Randomization failed")
      repeat(2) push_item(req);

      // 0-cycle bubble: arbitrate -> clk_hs_start -> immediate lp_clk_ack = 1
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.clk_hs_eligible_traffic.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;})
          `uvm_error("SEQ", "Randomization failed")
      repeat(2) push_item(req);
      req.lp_clk_ack = 1'b1;
      push_item(req);

      // Reset & verify clean recovery
      repeat(2) send_direct_item(1'b0);
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.available_test_packets.constraint_mode(1);
      if (!req.randomize() with {{sync_fifo_empty, completion_pkt_empty, request_pkt_empty} != 3'b111;})
          `uvm_error("SEQ", "Randomization failed")
      push_item(req);
      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      repeat(3) push_item(req);
    end
    repeat(2) send_direct_item(1'b0);

    // PR10_TC04: Mid-transfer input control & data perturbation before Chunk 2 + recovery
    repeat(25) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.only_one_arbitration_source.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      // Cycles 1-3: arbitrate -> data_valid -> Chunk 1
      repeat(3) push_item(req);

      // Cycle 4 (before Chunk 2): flip controls & invert payloads mid-packet
      req.active_flag          = 1'b0;
      req.avail_credit         = 1'b0;
      req.sync_fifo_empty      = 1'b1;
      req.completion_pkt_empty = 1'b1;
      req.request_pkt_empty    = 1'b1;
      req.sync_fifo_data       = ~req.sync_fifo_data;
      req.completion_pkt_data  = ~req.completion_pkt_data;
      req.request_pkt_data     = ~req.request_pkt_data;
      push_item(req);

      // Reset & verify clean recovery
      repeat(2) send_direct_item(1'b0);
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.available_test_packets.constraint_mode(1);
      if (!req.randomize() with {{sync_fifo_empty, completion_pkt_empty, request_pkt_empty} != 3'b111;})
          `uvm_error("SEQ", "Randomization failed")
      push_item(req);
      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      repeat(3) push_item(req);
    end
    repeat(2) send_direct_item(1'b0);
    repeat(3) send_direct_item(.sys_rst(1'b1));
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_ERROR_INJ_SEQUENCE_SVH
