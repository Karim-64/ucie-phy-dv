`ifndef PRIORITYREGISTERBLOCK_SBRX_PROTOCOL_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_PROTOCOL_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_protocol_sequence extends PriorityRegisterBlock_SBRX_base_sequence;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_protocol_sequence)

  function new(string name = "PriorityRegisterBlock_SBRX_protocol_sequence");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned gap;
    logic [2:0]  empty_mask;

    repeat(2) send_direct_item(1'b0);

    // PR07_TC01: pl_cfg_vld qualification across valid, empty, credit-blocked, and gated cycles
    repeat(30) begin
      // Valid single packet
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.only_one_arbitration_source.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      push_item(req);

      // All-empty cycles with non-zero dummy data on input buses
      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      repeat(3) push_item(req);

      // Credit-blocked Sync/Request cycles (Completion empty, avail_credit = 0)
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.test_packets.constraint_mode(1);
      if (!req.randomize() with {
        sys_rst == 1'b1; active_flag == 1'b1; lp_clk_ack == 1'b0;
        avail_credit == 1'b0; completion_pkt_empty == 1'b1;
        {sync_fifo_empty, request_pkt_empty} != 2'b11;
      })
          `uvm_error("SEQ", "Randomization failed")
      repeat(2) push_item(req);

      // Clock-gated stall & compliant wakeup
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.clk_hs_eligible_traffic.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;})
          `uvm_error("SEQ", "Randomization failed")
      push_item(req);
      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      repeat(2) push_item(req);
      req.lp_clk_ack = 1'b1;
      push_item(req);
      req.lp_clk_ack = 1'b0;
      repeat(3) push_item(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR07_TC02: Continuous back-to-back streaming (same-source and cross-source)
    for (int s = 0; s < 3; s++) begin
      empty_mask = ~(3'b001 << s);
      repeat(30) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        req.constraint_mode(0);
        req.available_test_packets.constraint_mode(1);
        if (!req.randomize() with {{sync_fifo_empty, completion_pkt_empty, request_pkt_empty} == empty_mask;})
            `uvm_error("SEQ", "Randomization failed")
        push_item(req);
      end
    end

    repeat(150) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.available_test_packets.constraint_mode(1);
      if (!req.randomize() with {{sync_fifo_empty, completion_pkt_empty, request_pkt_empty} != 3'b111;})
          `uvm_error("SEQ", "Randomization failed")
      push_item(req);
    end
    repeat(3) send_direct_item(.sys_rst(1'b1));
    repeat(2) send_direct_item(1'b0);

    // PR07_TC03: Read-enable mutual exclusion (one-hot0) & rd_en-to-pl_cfg_vld alignment
    repeat(200) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.full_randomize_reading.constraint_mode(1);
      req.test_packets_with_zeros.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      push_item(req);
    end
    repeat(3) send_direct_item(.sys_rst(1'b1));
    repeat(2) send_direct_item(1'b0);

    // PR07_TC04: Irregular idle gaps (1, 2, 3-10, 11-25 cycles) & clean post-idle restart
    for (int i = 0; i < 40; i++) begin
      case (i % 4)
        0: gap = 1;
        1: gap = 2;
        2: gap = $urandom_range(3, 10);
        default: gap = $urandom_range(11, 25);
      endcase

      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.only_one_arbitration_source.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      push_item(req);

      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      repeat(1 + gap) push_item(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR07_TC05: Minimum 1-packet bursts alternating with exact 1-cycle pl_cfg_vld idle gaps
    for (int i = 0; i < 60; i++) begin
      empty_mask = ~(3'b001 << (i % 3));
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.available_test_packets.constraint_mode(1);
      if (!req.randomize() with {{sync_fifo_empty, completion_pkt_empty, request_pkt_empty} == empty_mask;})
          `uvm_error("SEQ", "Randomization failed")
      push_item(req);

      // 2 empty cycles produce an exact 1-cycle pl_cfg_vld=0 gap between 2-chunk packets
      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      repeat(2) push_item(req);
    end

    repeat(3) send_direct_item(.sys_rst(1'b1));
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_PROTOCOL_SEQUENCE_SVH
