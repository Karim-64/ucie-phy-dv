`ifndef VALID_CHECKER_MBRX_VC_ACTIVE_ENABLE_THEN_DROP_SEQ_SVH
`define VALID_CHECKER_MBRX_VC_ACTIVE_ENABLE_THEN_DROP_SEQ_SVH

class valid_checker_mbrx_VC_active_enable_then_drop_seq extends valid_checker_mbrx_VC_base_seq;

  `uvm_object_utils(valid_checker_mbrx_VC_active_enable_then_drop_seq)
  `uvm_declare_p_sequencer(valid_checker_mbrx_VC_sequencer)

  function new(string name = "valid_checker_mbrx_VC_active_enable_then_drop_seq");
    super.new(name);
  endfunction

  virtual task body();

    bit [FRAME_LENGTH-1:0] all_err;

    `uvm_info(get_type_name(),
              "ACTIVE: Valid_EN enable then drop",
              UVM_LOW)

    enter_ltsm_reset();

    // Use the default width: 4 frames per chunk
    // RESET initializes Width_Degrade_reg to 3'b011.
    
    // Start a chunk with Valid_EN asserted
    send_frame(_ACTIVE);

    // Drop Valid_EN in the middle of the chunk
    drive_vc_item(.ltsm_state(_ACTIVE), .valid_en(1'b0));

    // Re-enable Valid_EN and send a complete chunk
    send_chunk(3'b011);

    // Start another chunk and inject an error
    send_frame(_ACTIVE);
    send_frame(_ACTIVE, 8'b0000_0001);

    // Drop Valid_EN before the chunk completes
    drive_vc_item(.ltsm_state(_ACTIVE), .valid_en(1'b0));

    // Re-enable and check that the next chunk is clean
    send_chunk(3'b011);

    // Drop Valid_EN for multiple cycles
    repeat (3)
      drive_vc_item(.ltsm_state(_ACTIVE), .valid_en(1'b0));

    // Resume traffic with a clean chunk
    send_chunk(3'b011);


    // Start a chunk normally
    send_frame(_ACTIVE);

    // Send part of the second frame
    for (int i = 0; i < FRAME_LENGTH/2; i++)
      send_ui(_ACTIVE, i);

    // Drop Valid_EN for exactly one cycle
    drive_vc_item(.ltsm_state(_ACTIVE), .sampled_bit(1'b1), .valid_en(1'b0));

    // Resume sending the remaining bits of the second frame
    for (int i = FRAME_LENGTH/2 + 1; i < FRAME_LENGTH; i++)
      send_ui(_ACTIVE, i);

    // Complete the remaining frames of the chunk
    for (int f = 2; f < 4; f++)
      send_frame(_ACTIVE);

    drive_vc_idle(2);

  endtask

endclass

`endif // VALID_CHECKER_MBRX_VC_ACTIVE_ENABLE_THEN_DROP_SEQ_SVH
