`ifndef VALID_CHECKER_MBRX_VC_WIDTH_DEGRADE_SEQ_SVH
`define VALID_CHECKER_MBRX_VC_WIDTH_DEGRADE_SEQ_SVH

class valid_checker_mbrx_VC_width_degrade_seq extends valid_checker_mbrx_VC_base_seq;
  `uvm_object_utils(valid_checker_mbrx_VC_width_degrade_seq)
  `uvm_declare_p_sequencer(valid_checker_mbrx_VC_sequencer)

  function new(string name = "valid_checker_mbrx_VC_width_degrade_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [WIDTH_DEGRADE_LENGTH-1:0] wd;
    `uvm_info(get_type_name(), "CAT-02: Width_Degrade and chunk length", UVM_LOW)

    enter_ltsm_reset();

    for (int v = 0; v < 8; v++) begin
      wd = v[WIDTH_DEGRADE_LENGTH-1:0];
      apply_width(wd, _ACTIVE);
      send_chunk(wd);
      send_chunk(wd, 0, 1);
    end
    
    // send another width without asserting width degrade update
    apply_width(3'b011, _ACTIVE);
    send_n_frames(.st(_ACTIVE), .n(4), .width_degrade(3'b001)); 


    send_n_frames(_ACTIVE, 2, -1, -1, 3'b011);
    send_frame_with_update(_ACTIVE, 3'b011, 3, 3'b000); 
    send_n_frames(_ACTIVE, 1, -1, -1, 3'b011);
    send_chunk(3'b000); 
    
    apply_width(3'b011, _ACTIVE);
    send_n_frames(_ACTIVE, 2, -1, -1, 3'b011);
    send_frame_with_update(_ACTIVE, 3'b011, 3, 3'b001); 
    send_n_frames(_ACTIVE, 1, -1, -1, 3'b011);
    send_chunk(3'b001); 
    
    // Test: updated during _RESET are ignored
    drive_vc_item(.ltsm_state(_RESET), .valid_en(1'b0),
                  .width_degrade_update(1'b1), .width_degrade(3'b010));
    
    send_chunk(3'b010); 

    // Width Degrade update during Repair/Train
    // MBINIT_REPAIRVAL
    enter_ltsm_reset();
    for (int i = 0; i < 128; i++) begin
      if (i == 64) begin
        // Width Degrade update during processing:
        // Update should be ignored.
        send_frame_with_update(_MBINIT_REPAIRVAL, 3'b011, 3, 3'b001);
      end
      else begin
        send_frame(_MBINIT_REPAIRVAL, '0, 1'b1, 3'b011);
      end
    end

    // MBTRAIN_VALVREF
    enter_ltsm_reset();
    for (int i = 0; i < 128; i++) begin
      if (i == 64) begin
        // Width Degrade update during processing:
        // Update should be ignored.
        send_frame_with_update(_MBTRAIN_VALVREF, 3'b011, 3, 3'b001);
      end
      else begin
        send_frame(_MBTRAIN_VALVREF, '0, 1'b1, 3'b011);
      end
    end

    // A Width_Degrade_Update pulse while in a non-checker state -> will nor be ignored
    enter_ltsm_reset();
    send_frame(.st(_SBINIT)); 
    send_ui(.st(_SBINIT), .ui(0), .valid_en(1'b1),
                  .width_degrade_update(1'b1), .width_degrade(3'b001));
    send_ui(.st(_SBINIT), .ui(1), .valid_en(1'b1));
    send_ui(.st(_SBINIT), .ui(2), .valid_en(1'b1));
    send_ui(.st(_SBINIT), .ui(3), .valid_en(1'b1));
    send_chunk(.wd(3'b001));
    
    drive_vc_idle(2);
    send_chunk(.wd(3'b001));

    drive_vc_idle(2);
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VC_WIDTH_DEGRADE_SEQ_SVH
