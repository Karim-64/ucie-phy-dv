`ifndef PATTERN_DETECTOR_SBRX_CAT1_RESET_SEQUENCE_SVH
`define PATTERN_DETECTOR_SBRX_CAT1_RESET_SEQUENCE_SVH

class Pattern_detector_SBRX_cat1_reset_sequence extends Pattern_detector_SBRX_base_sequence;
  `uvm_object_utils(Pattern_detector_SBRX_cat1_reset_sequence)

  function new(string name = "Pattern_detector_SBRX_cat1_reset_sequence");
    super.new(name);
  endfunction

  virtual task body();
    // ===========================================================================
    // CAT-01 — Reset & Initialization Behavior
    // ===========================================================================
    // TC-RST-01
    send_item_direct(0, valid_pattern, 1);

    // TC-RST-02
    send_item_direct(1, valid_pattern, 1);
    send_item_direct(0, valid_pattern, 1);
    send_item_direct(1, valid_pattern, 1);

    // TC-RST-03
    repeat(100) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.reset_recovery_and_timing.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-RST-04
    repeat(1000) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.reset_stress.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT1_RESET_SEQUENCE_SVH
