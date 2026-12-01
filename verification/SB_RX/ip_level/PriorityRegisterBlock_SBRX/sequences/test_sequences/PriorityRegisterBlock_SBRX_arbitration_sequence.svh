`ifndef PRIORITYREGISTERBLOCK_SBRX_ARBITRATION_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_ARBITRATION_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_arbitration_sequence extends PriorityRegisterBlock_SBRX_base_sequence;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_arbitration_sequence)

  function new(string name = "PriorityRegisterBlock_SBRX_arbitration_sequence");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned i;
    bit was_req;
    bit last_credit = 0;

    repeat(2) send_direct_item(1'b0);
    repeat(2) send_direct_item(.sys_rst(1'b1));

    // PR03_TC01
    repeat(100) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.three_way_arb_eligibility.constraint_mode(1);
      req.test_packets_with_zeros.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR03_TC02
    repeat(100) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.two_way_arb_eligibility.constraint_mode(1);
      req.test_packets_with_zeros.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR03_TC03
    repeat(3) send_direct_item(.sys_rst(1'b1));
    repeat(100) begin
      // make an arbitration
      begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.two_lowest_priority_eligibility.constraint_mode(1);
        req.test_packets.constraint_mode(1);
        if (!req.randomize())
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
      send_direct_item(.sys_rst(1'b1));
      begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.highest_priority_eligibility.constraint_mode(1);
        req.test_packets.constraint_mode(1);
        if (!req.randomize())
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
      send_direct_item(.sys_rst(1'b1));
      send_direct_item(.sys_rst(1'b1));
    end

    repeat(2) send_direct_item(1'b0);

    // PR03_TC04
    repeat(100) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.priority_with_credits.constraint_mode(1);
      req.test_packets_with_zeros.constraint_mode(1);
      if (!req.randomize() with {last_credit -> avail_credit == 1'b0; !last_credit -> avail_credit == 1'b1;})
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
      last_credit = req.avail_credit;
    end

    repeat(2) send_direct_item(1'b0);

    // PR03_TC05
    repeat(50) begin
    // make an arbitration
      begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.full_randomize_reading.constraint_mode(1);
        req.test_packets_with_zeros.constraint_mode(1);
        if (!req.randomize() with {active_flag == 1'b1; avail_credit == 1'b1;})
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
      // enable
      send_direct_item(.sys_rst(1'b1));
      // valid
      send_direct_item(.sys_rst(1'b1));
      // send cunck 1
      send_direct_item(.sys_rst(1'b1));
      // send cunck 2
      begin
        req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
        start_item(req);
        req.constraint_mode(0);
        req.available_test_packets.constraint_mode(1);
        if (!req.randomize() with {{sync_fifo_empty,completion_pkt_empty,request_pkt_empty} == 3'b111; avail_credit == 1'b0;})
            `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        if (p_sequencer != null)
          p_sequencer.seqr_aport.write(req);
      end
    end

  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_ARBITRATION_SEQUENCE_SVH
