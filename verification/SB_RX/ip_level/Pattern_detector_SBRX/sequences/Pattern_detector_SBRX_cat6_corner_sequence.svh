`ifndef PATTERN_DETECTOR_SBRX_CAT6_CORNER_SEQUENCE_SVH
`define PATTERN_DETECTOR_SBRX_CAT6_CORNER_SEQUENCE_SVH

class Pattern_detector_SBRX_cat6_corner_sequence extends Pattern_detector_SBRX_base_sequence;
  `uvm_object_utils(Pattern_detector_SBRX_cat6_corner_sequence)

  function new(string name = "Pattern_detector_SBRX_cat6_corner_sequence");
    super.new(name);
  endfunction

  virtual task body();
    // ===========================================================================
    // CAT-06 — Corner Cases, Aliasing & Bit-Level Stress
    // ===========================================================================
    // Initial reset so CAT-06 can run cleanly standalone as well as in regression
    send_item_direct(0, 64'h0, 0);

    // TC-CRN-01
    repeat(50) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.crn_near_miss_aliasing_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-CRN-02
    repeat(64) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.crn_parity_comp_double_flip_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-CRN-03
    for(i = 0; i < DATA_WIDTH; i++) begin
      send_item_direct(1, (64'h1 << i), 1);
      send_item_direct(1, ~(64'h1 << i), 1);
    end
    repeat(128) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.crn_walking_ones_zeros_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-CRN-04
    repeat(200) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.crn_other_ucie_packets_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-CRN-05
    repeat(100) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.crn_alternating_5555_aaaa_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-CRN-06
    repeat(5000) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.crn_full_random_soak_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT6_CORNER_SEQUENCE_SVH
