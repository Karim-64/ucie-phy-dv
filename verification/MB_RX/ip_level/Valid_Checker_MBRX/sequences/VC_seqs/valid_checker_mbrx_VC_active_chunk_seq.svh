`ifndef VALID_CHECKER_MBRX_VC_ACTIVE_CHUNK_SEQ_SVH
`define VALID_CHECKER_MBRX_VC_ACTIVE_CHUNK_SEQ_SVH

class valid_checker_mbrx_VC_active_chunk_seq extends valid_checker_mbrx_VC_base_seq;

  `uvm_object_utils(valid_checker_mbrx_VC_active_chunk_seq)
  `uvm_declare_p_sequencer(valid_checker_mbrx_VC_sequencer)

  function new(string name = "valid_checker_mbrx_VC_active_chunk_seq");
    super.new(name);
  endfunction

  task test_chunk_width(bit [2:0] wd);

    bit [FRAME_LENGTH-1:0] all_err;
    bit [FRAME_LENGTH-1:0] multi_err;
    int chunk_len;

    chunk_len = valid_checker_mbrx_VC_sequence_item::chunk_len_for(wd);
    all_err   = '1;
    multi_err = 8'b1010_0000;

    // 1. Error-free chunk
    send_chunk(wd);

    // 2. Error at first UI
    send_chunk(wd, 0, 0);

    // 3. Error at last UI of last frame
    send_chunk(wd, chunk_len-1, FRAME_LENGTH-1);

    // 4. Error in a middle frame
    send_chunk(wd, chunk_len/2, FRAME_LENGTH/2);

    // 5. Errors in first and last frames
    for (int f = 0; f < chunk_len; f++) 
      send_frame(_ACTIVE, (f == 0 || f == chunk_len-1) ? all_err : '0, 1'b1, wd);
    
    // 6. Multiple bad UIs in the same frame (not just one bit)
    //    Frame_Error is a single flag, so the result must match a
    //    single-bit error exactly: still one Chunk_Errored pulse.
    send_frame(_ACTIVE, multi_err, 1'b1, wd);
    send_n_frames(_ACTIVE, chunk_len - 1, -1, -1, wd);

    // 7. Check recovery after an erroneous chunk
    send_chunk(wd);
  endtask

  virtual task body();

    `uvm_info(get_type_name(), "ACTIVE chunk checking", UVM_LOW)

    enter_ltsm_reset();

    // Normal width: 4 frames per chunk
    apply_width(3'b011);
    test_chunk_width(3'b011);

    // Degraded width: 8 frames per chunk
    apply_width(3'b001);
    test_chunk_width(3'b001);

    // Degraded width: 8 frames per chunk
    apply_width(3'b010);
    test_chunk_width(3'b010);

    // Invalid Width
    apply_width(3'b000);
    send_chunk(3'b000);

    apply_width(3'b100);
    send_chunk(3'b100);

    apply_width(3'b001);
    send_chunk(3'b001);

    send_ui(.st(_ACTIVE), .ui(0), .width_degrade_update(1), .width_degrade(3'b011));
    for (int i = 1; i < 8; i++) send_ui(.st(_ACTIVE), .ui(i), .width_degrade(3'b011));

    send_n_frames(.st(_ACTIVE), .n(3));

    apply_width(3'b011);
    send_chunk(3'b011);

    drive_vc_item(.ltsm_state(_ACTIVE), .valid_en(0), .width_degrade_update(1), .width_degrade(3'b010));

    send_chunk(3'b010);

    apply_width(3'b001);
    send_chunk(3'b001);

    drive_vc_item(.ltsm_state(_ACTIVE), .valid_en(0), .width_degrade_update(1), .width_degrade(3'b011));

    send_chunk(3'b011);

    drive_vc_idle(2);

  endtask

endclass

`endif // VALID_CHECKER_MBRX_VC_ACTIVE_CHUNK_SVH