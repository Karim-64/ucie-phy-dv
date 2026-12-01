`ifndef PRIORITYREGISTERBLOCK_SBRX_STRESS_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_STRESS_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_stress_sequence extends PriorityRegisterBlock_SBRX_base_sequence;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_stress_sequence)

  function new(string name = "PriorityRegisterBlock_SBRX_stress_sequence");
    super.new(name);
  endfunction

  virtual task body();
    repeat(2) send_direct_item(1'b0);

    // PR09_TC01
    repeat(11000) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.high_volume_mixed_stress.constraint_mode(1);
      req.test_packets_with_zeros.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end
    repeat(3) send_direct_item(.sys_rst(1'b1));
    repeat(2) send_direct_item(1'b0);

    // PR09_TC02
    repeat(200) begin
      if ($urandom_range(0, 1)) begin
        // Stress with Active burst with heavy credit & emptiness churn

        repeat($urandom_range(4, 12)) begin
          req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
          start_item(req);
          req.constraint_mode(0);
          req.high_volume_mixed_stress.constraint_mode(1);
          req.test_packets_with_zeros.constraint_mode(1);
          if (!req.randomize() with {avail_credit dist {1'b1 := 60, 1'b0 := 40};})
              `uvm_error("SEQ", "Randomization failed")
          finish_item(req);
          if (p_sequencer != null)
            p_sequencer.seqr_aport.write(req);
        end
        {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
        repeat(3) push_item(req);
      end else begin
        // Clock-gated credit-blocked / empty cycles (no clk_hs_start) [just failing arbitration]
        repeat($urandom_range(0, 4)) begin
          req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
          start_item(req);
          req.constraint_mode(0);
          if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0; avail_credit == 1'b0; completion_pkt_empty == 1'b1;})
              `uvm_error("SEQ", "Randomization failed")
          finish_item(req);
          if (p_sequencer != null)
            p_sequencer.seqr_aport.write(req);
        end

        // Clock-gated eligible traffic with randomized lp_clk_ack delay & input churn
        repeat($urandom_range(1, 3)) begin
          // correct arbitration
          req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
          start_item(req);
          req.constraint_mode(0);
          req.clk_hs_eligible_traffic.constraint_mode(1);
          req.test_packets_with_zeros.constraint_mode(1);
          if (!req.randomize() with {sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;})
              `uvm_error("SEQ", "Randomization failed")
          finish_item(req);
          if (p_sequencer != null)
            p_sequencer.seqr_aport.write(req);
            
          // validity and waiting to active connection
          repeat($urandom_range(2, 10)) begin
            req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
            start_item(req);
            req.constraint_mode(0);
            req.test_packets_with_zeros.constraint_mode(1);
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
      end
    end
    repeat(2) send_direct_item(1'b0);

    // PR09_TC03
    repeat(50) begin
      // 1) Zero-credit contention stall regime (Sync & Request blocked)
      repeat($urandom_range(15, 40)) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.test_packets.constraint_mode(1);
        if (!req.randomize() with {
          sys_rst == 1'b1; active_flag == 1'b1; lp_clk_ack == 1'b0; avail_credit == 1'b0;
          {sync_fifo_empty, completion_pkt_empty, request_pkt_empty} == 3'b010;
        })
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end

      // 2) Clock-gated 3-way full-contention stall regime
      repeat($urandom_range(20, 60)) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.test_packets.constraint_mode(1);
        if (!req.randomize() with {
          sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0;
          {sync_fifo_empty, completion_pkt_empty, request_pkt_empty} == 3'b000;
        })
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end

      // Wakeup via compliant lp_clk_ack OR recover via random reset pulse
      if ($urandom_range(0, 4) != 0) begin
        send_direct_item(.sys_rst(1'b1), .active_flag(1'b0), .lp_clk_ack(1'b1));
        {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
        repeat(2) push_item(req);
      end else begin
        repeat($urandom_range(1, 5)) send_direct_item(1'b0);
      end

      // 3) Fast active drain burst
      repeat($urandom_range(20, 40)) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.high_volume_mixed_stress.constraint_mode(1);
        req.test_packets.constraint_mode(1);
        if (!req.randomize() with {avail_credit == 1'b1;})
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
      {req.sync_fifo_empty, req.completion_pkt_empty, req.request_pkt_empty} = 3'b111;
      repeat(3) push_item(req);
    end
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_STRESS_SEQUENCE_SVH
