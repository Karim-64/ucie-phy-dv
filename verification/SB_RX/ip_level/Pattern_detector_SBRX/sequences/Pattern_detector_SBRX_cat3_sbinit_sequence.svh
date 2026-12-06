`ifndef PATTERN_DETECTOR_SBRX_CAT3_SBINIT_SEQUENCE_SVH
`define PATTERN_DETECTOR_SBRX_CAT3_SBINIT_SEQUENCE_SVH

class Pattern_detector_SBRX_cat3_sbinit_sequence extends Pattern_detector_SBRX_base_sequence;
  `uvm_object_utils(Pattern_detector_SBRX_cat3_sbinit_sequence)

  function new(string name = "Pattern_detector_SBRX_cat3_sbinit_sequence");
    super.new(name);
  endfunction

  virtual task body();
    // ===========================================================================
    // CAT-03 — SBINIT Out of Reset Detection — sb_o_detected
    // ===========================================================================
    // TC-SBO-01
    send_item_direct(0, 64'h0, 0);
    send_SBINIT_out_of_Reset(1, 1);

    // TC-SBO-02
    repeat(20) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.sbinit_cp_parity_error_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-SBO-03
    repeat(64) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.sbinit_invalid_opcode_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-SBO-04
    repeat(200) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.sbinit_invalid_msgcode_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-SBO-05
    repeat(32) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.sbinit_result_sweep_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-SBO-06
    repeat(100) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.sbinit_secondary_fields_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-SBO-07
    repeat(100) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.sbinit_srcid_dstid_var_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-SBO-08
    repeat(500) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.sbinit_rsvd_and_corrupted_c.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT3_SBINIT_SEQUENCE_SVH
