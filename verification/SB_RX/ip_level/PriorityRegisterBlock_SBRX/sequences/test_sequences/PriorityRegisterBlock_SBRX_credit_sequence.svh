`ifndef PRIORITYREGISTERBLOCK_SBRX_CREDIT_SEQUENCE_SVH
`define PRIORITYREGISTERBLOCK_SBRX_CREDIT_SEQUENCE_SVH

class PriorityRegisterBlock_SBRX_credit_sequence extends PriorityRegisterBlock_SBRX_base_sequence;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_credit_sequence)

  function new(string name = "PriorityRegisterBlock_SBRX_credit_sequence");
    super.new(name);
  endfunction

  virtual task body();

    repeat(2) send_direct_item(1'b0);
    repeat(2) send_direct_item(.sys_rst(1'b1));

    // PR04_TC01
    repeat(1000) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.credit_eligibility.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR04_TC02
    repeat(200) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.only_one_arbitration_source.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR04_TC03
    repeat(200) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.only_completion_eligibility.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize() with {avail_credit == 1'b0;})
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

    repeat(2) send_direct_item(1'b0);

    // PR04_TC04
    repeat(500) begin
      req = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.identical_payload_diff_bit64.constraint_mode(1);
      req.test_packets.constraint_mode(1);
      if (!req.randomize())
          `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      if (p_sequencer != null)
        p_sequencer.seqr_aport.write(req);
    end

  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_CREDIT_SEQUENCE_SVH
