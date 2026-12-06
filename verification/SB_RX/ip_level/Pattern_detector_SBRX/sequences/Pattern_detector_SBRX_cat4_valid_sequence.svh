`ifndef PATTERN_DETECTOR_SBRX_CAT4_VALID_SEQUENCE_SVH
`define PATTERN_DETECTOR_SBRX_CAT4_VALID_SEQUENCE_SVH

class Pattern_detector_SBRX_cat4_valid_sequence extends Pattern_detector_SBRX_base_sequence;
  `uvm_object_utils(Pattern_detector_SBRX_cat4_valid_sequence)

  function new(string name = "Pattern_detector_SBRX_cat4_valid_sequence");
    super.new(name);
  endfunction

  virtual task body();
    // ===========================================================================
    // CAT-04 — Input Qualification & Enable Gating — data_valid
    // ===========================================================================
    // TC-VLD-01
    send_item_direct(0, 64'h0, 0);
    repeat(10) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.vld_pattern_ignored_when_low_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-VLD-02
    repeat(10) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.vld_sbinit_ignored_when_low_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-VLD-03
    send_item_direct(0, 64'h0, 0);
    send_item_direct(1, valid_pattern, 0);
    send_item_direct(1, valid_pattern, 1);
    send_item_direct(1, valid_pattern, 0);
    send_item_direct(1, valid_pattern, 1);
    send_item_direct(1, valid_pattern, 0);
    send_SBINIT_out_of_Reset(1, 0);
    send_SBINIT_out_of_Reset(1, 1);
    send_SBINIT_out_of_Reset(1, 0);
    repeat(100) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.vld_single_cycle_strobe_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-VLD-04
    send_item_direct(0, 64'h0, 0);
    send_item_direct(1, valid_pattern, 1);
    send_item_direct(1, valid_pattern, 1);
    send_item_direct(1, valid_pattern, 0);
    send_item_direct(1, valid_pattern, 0);
    send_SBINIT_out_of_Reset(1, 1);
    send_SBINIT_out_of_Reset(1, 0);
    send_SBINIT_out_of_Reset(1, 0);

    // TC-VLD-05
    repeat(300) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.vld_duty_cycle_modulation_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-VLD-06
    send_item_direct(0, 64'h0, 0);
    send_item_direct(1, valid_pattern, 1);
    repeat(256) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.vld_long_idle_gap_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end
    send_item_direct(1, valid_pattern, 1);
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT4_VALID_SEQUENCE_SVH
