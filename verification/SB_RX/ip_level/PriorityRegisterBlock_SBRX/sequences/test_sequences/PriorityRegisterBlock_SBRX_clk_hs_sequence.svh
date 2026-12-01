`ifndef PRIORITYREGISTERBLOCK_SBRX_CLK_HS_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_CLK_HS_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_clk_hs_sequence extends PriorityRegisterBlock_SBRX_base_sequence;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_clk_hs_sequence)

  function new(string name = "PriorityRegisterBlock_SBRX_clk_hs_sequence");
    super.new(name);
  endfunction

  virtual task body();
    logic old_active = 1;
    logic option = 0;
    repeat(2) send_direct_item(1'b0);

    // PR05_TC01
    repeat (100) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      if (!req.randomize() with {sys_rst == 1'b1;lp_clk_ack==0;active_flag == 1'b1;})
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR05_TC02
    repeat (20) begin
      //arbitration
      begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.clk_hs_eligible_traffic.constraint_mode(1);
        if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;})
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end

      //start handshake
      begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;})
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end

      repeat($urandom_range(1,8)) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;})
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end

      begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b1;})
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
    end
    repeat(2) send_direct_item(.sys_rst(1'b1), .active_flag(1'b0));
    repeat(2) send_direct_item(1'b0);

    // PR05_TC03
    repeat(10) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.clk_hs_eligible_traffic.constraint_mode(1);
      if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;})
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);

      repeat($urandom_range(80,150)) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;})
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end

      send_direct_item(.sys_rst(1'b1), .active_flag(1'b0), .lp_clk_ack(1'b1));
      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      repeat(2) push_item(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR05_TC04
    repeat(40) begin
      if (old_active) begin
        repeat($urandom_range(3, 8)) begin
          req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
          start_item(req);
          req.constraint_mode(0);
          req.test_packets.constraint_mode(1);
          if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b1; lp_clk_ack == 1'b0;})
              `uvm_error("SEQ", "Randomization failed")
          finish_item(req);
          if (p_sequencer != null)
            p_sequencer.seqr_aport.write(req);
        end
        {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
        repeat($urandom_range(3, 5)) push_item(req);
      end else begin
        repeat($urandom_range(0, 2)) send_direct_item(.sys_rst(1'b1), .active_flag(1'b0));
        repeat($urandom_range(1, 3)) begin
          req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
          start_item(req);
          req.constraint_mode(0);
          req.clk_hs_eligible_traffic.constraint_mode(1);
          req.test_packets.constraint_mode(1);
          if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;})
              `uvm_error("SEQ", "Randomization failed")
          finish_item(req);
          if (p_sequencer != null)
            p_sequencer.seqr_aport.write(req);

          {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
          repeat($urandom_range(1, 3)) push_item(req);
          req.lp_clk_ack = 1'b1;
          push_item(req);
          req.lp_clk_ack = 1'b0;
          repeat(2) push_item(req);
        end
      end
      old_active = !old_active;
    end

    repeat(2) send_direct_item(1'b0);

    // PR05_TC05
    repeat(100) begin
      send_direct_item(1'b0);
      option = $urandom_range(0, 1);

      // arb + enabel
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.full_randomize_reading.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize() with {avail_credit == 1'b1; {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} inside {[3'b000 : 3'b110]};})
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);

      // first to valid / second to cunck 1
      if (!option) repeat(2) push_item(req);

      req.active_flag = 1'b0;
      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      // deassert active_flag
      repeat($urandom_range(1, 3)) push_item(req);

      // assert ack
      req.lp_clk_ack = 1'b1;
      push_item(req);
      req.lp_clk_ack = 1'b0;
      repeat(2) push_item(req);
    end

  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_CLK_HS_SEQUENCE_SVH
