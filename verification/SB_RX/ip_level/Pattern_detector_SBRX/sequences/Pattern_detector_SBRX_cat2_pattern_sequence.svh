`ifndef PATTERN_DETECTOR_SBRX_CAT2_PATTERN_SEQUENCE_SVH
`define PATTERN_DETECTOR_SBRX_CAT2_PATTERN_SEQUENCE_SVH

class Pattern_detector_SBRX_cat2_pattern_sequence extends Pattern_detector_SBRX_base_sequence;
  `uvm_object_utils(Pattern_detector_SBRX_cat2_pattern_sequence)

  function new(string name = "Pattern_detector_SBRX_cat2_pattern_sequence");
    super.new(name);
  endfunction

  virtual task body();
    // ===========================================================================
    // CAT-02 — Clock Pattern Detection — pattern_detected
    // ===========================================================================
    // TC-PAT-01
    send_item_direct(0, valid_pattern, 1);
    send_item_direct(1, valid_pattern, 1);
    send_item_direct(1, valid_pattern, 1);

    // TC-PAT-02
    repeat(500) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.pattern_consecutiveness.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-PAT-03
    for(i = 0 ; i < 2*DATA_WIDTH ; i++) begin
      if(i%2 == 0) send_item_direct(1, valid_pattern, 1);
      else begin
        logic [DATA_WIDTH-1:0] invalid_pattern = valid_pattern ^ (64'h1 << (i/2));
        send_item_direct(1, invalid_pattern, 1);
      end
    end

    // TC-PAT-04
    send_item_direct(1, 64'h0000_0000_0000_0000, 1);
    send_item_direct(1, 64'hFFFF_FFFF_FFFF_FFFF, 1);
    send_item_direct(1, 64'hAAAA_AAAA_AAAA_AAAA, 1);
    repeat(1000) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.stress_pattern.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // TC-PAT-05
    repeat(2) begin
      send_item_direct(1, valid_pattern, 1);
    end
    send_item_direct(0, valid_pattern, 1);

    repeat(4) begin
      send_item_direct(1, valid_pattern, 1);
    end
    send_item_direct(0, valid_pattern, 1);

    repeat(8) begin
      send_item_direct(1, valid_pattern, 1);
    end
    send_item_direct(0, valid_pattern, 1);

    // TC-PAT-06
    repeat(1000) begin
      req = Pattern_detector_SBRX_sequence_item::type_id::create("req");
      start_item(req);
      req.constraint_mode(0);
      req.inverted_bit_C.constraint_mode(1);
      req.interleaved_pattern_stream.constraint_mode(1);
      if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_CAT2_PATTERN_SEQUENCE_SVH
