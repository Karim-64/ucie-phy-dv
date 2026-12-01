`ifndef PRIORITYREGISTERBLOCK_SBRX_RESET_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_RESET_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_reset_sequence extends PriorityRegisterBlock_SBRX_base_sequence;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_reset_sequence)

  function new(string name = "PriorityRegisterBlock_SBRX_reset_sequence");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned i;

    // PR01_TC01
    repeat(10) send_direct_item(1'b0);
    repeat(5)  send_direct_item(.sys_rst(1'b1));

    // PR01_TC02
    repeat(20) begin
      repeat($urandom_range(1,12)) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        if (!req.randomize() with {req.sys_rst == sys_rst; active_flag == 1'b1; lp_clk_ack == 1'b0; {sync_fifo_empty,completion_pkt_empty,request_pkt_empty} == 3'b111;})
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
    end
    repeat(5)  send_direct_item(.sys_rst(1'b1));

    // PR01_TC03
    repeat(100) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.reset_with_non_empty_randomize.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end
    repeat(5)  send_direct_item(.sys_rst(1'b1));

    // PR01_TC04
    send_direct_item(.sys_rst(1'b1));
    i = 0;
    repeat(20) begin
      i = i % 3;
      // make an arbitration
      begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.only_one_arbitration_source.constraint_mode(1);
        if (!req.randomize())
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
      send_direct_item(.sys_rst(1'b1));
      if (i == 0) send_direct_item(.sys_rst(1'b0));
      begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.available_test_packets.constraint_mode(1);
        if (!req.randomize())
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
      if (i == 1) send_direct_item(.sys_rst(1'b0));
      send_direct_item(.sys_rst(1'b1));
      if (i == 2) send_direct_item(.sys_rst(1'b0));
      send_direct_item(.sys_rst(1'b1));

      i++;
    end

    // PR01_TC05
    send_direct_item(.sys_rst(1'b1));
    i = 0;
    repeat(20) begin
      i = i % 3;
      begin
        // enabling operation
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.only_one_arbitration_source.constraint_mode(1);
        if (!req.randomize() with { sys_rst == 1'b1; active_flag == 1'b0; lp_clk_ack == 1'b0; })
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
      // start hanshake cycle
      send_direct_item(.sys_rst(1'b1), .active_flag(1'b0));
      
      if (i == 2)
        send_direct_item(.sys_rst(1'b1), .active_flag(1'b0), .lp_clk_ack(1'b1));
      send_direct_item(.sys_rst(1'b0), .active_flag(1'b0), .lp_clk_ack(i == 1)); 
      i++;
    end

    // PR01_TC06
    send_direct_item(.sys_rst(1'b1));
    repeat(25) begin
      repeat($urandom_range(1, 8))  send_direct_item(1'b0);
      repeat($urandom_range(0, 3))  send_direct_item(.sys_rst(1'b1));
      repeat($urandom_range(6, 12)) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.weighted_randomize.constraint_mode(1);
        req.test_packets.constraint_mode(1);
        if (!req.randomize() with { sys_rst == 1'b1; })
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
    end

    // PR01_TC07
    repeat(50) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      req.constraint_mode(0);
      req.reset_exit_loaded_queues.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize() with { sys_rst == 1'b0; })
          `uvm_error("SEQ", "Randomization failed")
      repeat($urandom_range(1, 3)) push_item(req);
      req.sys_rst = 1'b1;
      repeat(2) push_item(req);
      req.lp_clk_ack = ~req.active_flag;
      repeat(3) push_item(req);
    end

    // PR01_TC08
    repeat(60) begin
      send_direct_item(1'b0);
      repeat($urandom_range(1, 4)) begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.min_pulse_reset_traffic.constraint_mode(1);
        req.test_packets.constraint_mode(1);
        if (!req.randomize() with { sys_rst == 1'b1; })
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
    end
    send_direct_item(1'b0);
    repeat(5) send_direct_item(.sys_rst(1'b1));
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_RESET_SEQUENCE_SVH
