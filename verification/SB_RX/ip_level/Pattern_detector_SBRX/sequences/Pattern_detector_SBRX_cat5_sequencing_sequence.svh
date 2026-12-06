`ifndef PATTERN_DETECTOR_SBRX_CAT5_SEQUENCING_SEQUENCE_SVH
`define PATTERN_DETECTOR_SBRX_CAT5_SEQUENCING_SEQUENCE_SVH

class Pattern_detector_SBRX_cat5_sequencing_sequence extends Pattern_detector_SBRX_base_sequence;
  `uvm_object_utils(Pattern_detector_SBRX_cat5_sequencing_sequence)

  function new(string name = "Pattern_detector_SBRX_cat5_sequencing_sequence");
    super.new(name);
  endfunction

  virtual task body();
    // ===========================================================================
    // CAT-05 — Output Independence, Mutual Exclusivity & Startup Sequencing
    // ===========================================================================
    // TC-SEQ-01
    send_item_direct(0, 64'h0, 0);
    repeat(2) begin
      send_item_direct(1, valid_pattern, 1);
    end
    repeat(4) begin
      send_item_direct(1, valid_pattern, 1);
    end
    send_item_direct(1, 64'h0, 0);
    repeat(4) begin
      send_SBINIT_out_of_Reset(1, 1);
    end

    // TC-SEQ-02
    send_item_direct(1, valid_pattern, 1);
    send_item_direct(1, valid_pattern, 1);
    send_SBINIT_out_of_Reset(1, 1);
    repeat(200) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.seq_mutual_exclusivity_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-SEQ-03
    send_item_direct(0, 64'h0, 0);
    send_SBINIT_out_of_Reset(1, 1);
    send_SBINIT_out_of_Reset(1, 1);

    // TC-SEQ-04
    send_item_direct(0, 64'h0, 0);
    send_item_direct(1, valid_pattern, 1);
    send_SBINIT_out_of_Reset(1, 1);
    send_item_direct(1, valid_pattern, 1);

    // TC-SEQ-05
    repeat(20) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.seq_repeated_sbinit_burst_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-SEQ-06
    send_item_direct(0, 64'h0, 0);
    send_item_direct(1, valid_pattern, 1);
    send_item_direct(1, valid_pattern, 1);
    send_SBINIT_out_of_Reset(1, 1);
    send_item_direct(1, valid_pattern, 1);
    send_item_direct(1, valid_pattern, 1);
    repeat(200) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.seq_retraining_cycle_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT5_SEQUENCING_SEQUENCE_SVH
