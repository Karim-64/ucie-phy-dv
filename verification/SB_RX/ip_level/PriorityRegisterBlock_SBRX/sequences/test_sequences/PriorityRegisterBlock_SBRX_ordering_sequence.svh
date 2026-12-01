`ifndef PRIORITYREGISTERBLOCK_SBRX_ORDERING_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_ORDERING_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_ordering_sequence extends PriorityRegisterBlock_SBRX_base_sequence;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_ordering_sequence)

  function new(string name = "PriorityRegisterBlock_SBRX_ordering_sequence");
    super.new(name);
  endfunction

  virtual task body();
    logic [15:0] pkt_id = 16'h0001;
    logic [2:0]  empty_mask;
    logic [2:0]  switch_tour[7] = '{3'b011, 3'b101, 3'b110, 3'b011, 3'b110, 3'b101, 3'b011};
    logic [63:0] same_payload;

    repeat(2) send_direct_item(1'b0);

    // PR08_TC01: Intra-source FIFO ordering & exactly-once delivery with monotonic IDs
    for (int s = 0; s < 3; s++) begin
      empty_mask = ~(3'b001 << s);
      repeat(30) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        req.constraint_mode(0);
        if (!req.randomize() with {
          sys_rst == 1'b1; active_flag == 1'b1; lp_clk_ack == 1'b0; avail_credit == 1'b1;
          {sync_fifo_empty, completion_pkt_empty, request_pkt_empty} == empty_mask;
          sync_fifo_data[63:0]      == {16'h1000, pkt_id, 16'h1FFF, pkt_id};
          completion_pkt_data[63:0] == {16'h2000, pkt_id, 16'h2FFF, pkt_id};
          request_pkt_data[63:0]    == {16'h3000, pkt_id, 16'h3FFF, pkt_id};
        })
            `uvm_error("SEQ", "Randomization failed")
        push_item(req);
        {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
        push_item(req);
        pkt_id++;
      end
      repeat(2) push_item(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR08_TC02: Rapid switching across all 6 source-switch pairs (S<->C, S<->R, C<->R)
    repeat(20) begin
      foreach (switch_tour[idx]) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        req.constraint_mode(0);
        if (!req.randomize() with {
          sys_rst == 1'b1; active_flag == 1'b1; lp_clk_ack == 1'b0; avail_credit == 1'b1;
          {sync_fifo_empty, completion_pkt_empty, request_pkt_empty} == switch_tour[idx];
          sync_fifo_data[63:0]      == {16'hA100, pkt_id, 16'hA200, pkt_id};
          completion_pkt_data[63:0] == {16'hB100, pkt_id, 16'hB200, pkt_id};
          request_pkt_data[63:0]    == {16'hC100, pkt_id, 16'hC200, pkt_id};
        })
            `uvm_error("SEQ", "Randomization failed")
        push_item(req);
        {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
        push_item(req);
        pkt_id++;
      end
    end
    repeat(2) push_item(req);
    repeat(2) send_direct_item(1'b0);

    // PR08_TC03: Exactly-once preservation across credit stalls & clock-handshake stalls
    repeat(25) begin
      // Credit stall on head-of-line Sync/Request packet, then release credit
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      if (!req.randomize() with {
        sys_rst == 1'b1; active_flag == 1'b1; lp_clk_ack == 1'b0; avail_credit == 1'b0;
        {sync_fifo_empty, completion_pkt_empty, request_pkt_empty} inside {3'b011, 3'b110};
        sync_fifo_data[63:0]   == {16'hD100, pkt_id, 16'hD200, pkt_id};
        request_pkt_data[63:0] == {16'hD300, pkt_id, 16'hD400, pkt_id};
      })
          `uvm_error("SEQ", "Randomization failed")
      repeat($urandom_range(2, 4)) push_item(req);
      req.avail_credit = 1'b1;
      push_item(req);
      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      repeat(3) push_item(req);
      pkt_id++;

      // Clock-handshake stall on head-of-line packet, then acknowledge and deliver
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.clk_hs_eligible_traffic.constraint_mode(1);
      if (!req.randomize() with {
        sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;
        sync_fifo_data[63:0]      == {16'hD500, pkt_id, 16'hD600, pkt_id};
        completion_pkt_data[63:0] == {16'hD700, pkt_id, 16'hD800, pkt_id};
        request_pkt_data[63:0]    == {16'hD900, pkt_id, 16'hDA00, pkt_id};
      })
          `uvm_error("SEQ", "Randomization failed")
      push_item(req);
      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      repeat($urandom_range(2, 5)) push_item(req);
      req.lp_clk_ack = 1'b1;
      push_item(req);
      req.lp_clk_ack = 1'b0;
      repeat(3) push_item(req);
      pkt_id++;
    end

    repeat(2) send_direct_item(1'b0);

    // PR08_TC04: Pre-reset (Epoch 0) vs post-reset (Epoch 1) ordering & ghost prevention
    repeat(25) begin
      // Epoch 0 traffic interrupted mid-flight by reset
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.only_one_arbitration_source.constraint_mode(1);
      if (!req.randomize() with {
        sync_fifo_data[63:0]      == {16'hE000, pkt_id, 16'hE0FF, pkt_id};
        completion_pkt_data[63:0] == {16'hE000, pkt_id, 16'hE0FF, pkt_id};
        request_pkt_data[63:0]    == {16'hE000, pkt_id, 16'hE0FF, pkt_id};
      })
          `uvm_error("SEQ", "Randomization failed")
      repeat($urandom_range(1, 3)) push_item(req);
      pkt_id++;

      // Reset boundary
      repeat($urandom_range(1, 3)) send_direct_item(1'b0);

      // Clean Epoch 1 post-reset packets
      repeat(3) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        req.constraint_mode(0);
        req.only_one_arbitration_source.constraint_mode(1);
        if (!req.randomize() with {
          sync_fifo_data[63:0]      == {16'hE100, pkt_id, 16'hE1FF, pkt_id};
          completion_pkt_data[63:0] == {16'hE100, pkt_id, 16'hE1FF, pkt_id};
          request_pkt_data[63:0]    == {16'hE100, pkt_id, 16'hE1FF, pkt_id};
        })
            `uvm_error("SEQ", "Randomization failed")
        push_item(req);
        {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
        push_item(req);
        pkt_id++;
      end
      repeat(2) push_item(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR08_TC05: Consecutive identical 64-bit payloads back-to-back (2-6 copies, no false drop)
    for (int grp = 0; grp < 25; grp++) begin
      same_payload = (grp % 5 == 0) ? {2{{$urandom()}}} : {$urandom(), $urandom()};
      repeat($urandom_range(2, 6)) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        req.constraint_mode(0);
        req.only_one_arbitration_source.constraint_mode(1);
        if (!req.randomize() with {
          sync_fifo_data[63:0]      == same_payload;
          completion_pkt_data[63:0] == same_payload;
          request_pkt_data[63:0]    == same_payload;
        })
            `uvm_error("SEQ", "Randomization failed")
        push_item(req);
        {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
        push_item(req);
      end
      repeat(2) push_item(req);
    end

    repeat(3) send_direct_item(.sys_rst(1'b1));
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_ORDERING_SEQUENCE_SVH
