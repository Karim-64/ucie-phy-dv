`ifndef DEMAPPER_MBRX_MB_WIDTH_UPDATE_SEQ_SVH
`define DEMAPPER_MBRX_MB_WIDTH_UPDATE_SEQ_SVH

class Demapper_MBRX_MB_width_update_seq extends Demapper_MBRX_MB_base_seq;
  `uvm_object_utils(Demapper_MBRX_MB_width_update_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_MB_sequencer)

  function new(string name = "Demapper_MBRX_MB_width_update_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [WIDTH_DEGRADE_LENGTH-1:0] invalid_widths[5] = '{3'b000, 3'b100, 3'b101, 3'b110, 3'b111};
    `uvm_info(get_type_name(), "Start Demapper WIDTH_UPDATE seq", UVM_LOW)
    // Normal width: 16 bytes in one capture
    apply_width_update(3'b011, _MBTRAIN_REPAIR);
    send_chunk(.w(3'b011));

    // Degraded mode 1: first 8 lanes
    apply_width_update(3'b001, _MBTRAIN_REPAIR);
    send_chunk(.w(3'b001), .st(_ACTIVE));

    // Degraded mode 2: second 8 lanes
    apply_width_update(3'b010, _MBTRAIN_REPAIR);
    send_chunk(.w(3'b010), .st(_ACTIVE));

    idle(.n(5), .st(_ACTIVE), .w(3'b010));

    `uvm_info(get_type_name(), "Start Demapper width-update-mid-chunk seq (negative)", UVM_LOW)
    apply_width_update(3'b011, _MBTRAIN_REPAIR);

    drive_mb_item(.valid_detected(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b011));
    repeat (2)
      drive_mb_item(.deser_done(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b011));

    drive_mb_item(.deser_done(1'b1), .ltsm_state(_ACTIVE), .width_degrade_update(1), .width_degrade(3'b001));   // illegal: mid-chunk, Test_Processing=1

    drive_mb_item(.deser_done(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b001), .valid_frame_err(1));

      drive_mb_item(.valid_detected(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b001));
    repeat (3)
      drive_mb_item(.deser_done(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b001));
      drive_mb_item(.deser_done(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b001), .valid_frame_err(1));
    idle(.n(10), .st(_ACTIVE), .w(3'b001));

    // Invalid widths
    foreach(invalid_widths[i]) begin
      apply_width_update(invalid_widths[i], _MBTRAIN_REPAIR);
      repeat(8) drive_mb_item(.deser_done(1'b1), .ltsm_state(_ACTIVE), .width_degrade(invalid_widths[i]));
    end


     `uvm_info(get_type_name(), "Start Demapper double-width-update seq", UVM_LOW)

      apply_width_update(3'b001, _MBTRAIN_REPAIR);
      apply_width_update(3'b010, _MBTRAIN_REPAIR);
      send_chunk(.w(3'b010));   // must behave as 010

      apply_width_update(3'b011, _MBTRAIN_REPAIR);
      idle(.n(1));
      apply_width_update(3'b001, _MBTRAIN_REPAIR);
      send_chunk(.w(3'b001));
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_WIDTH_UPDATE_SEQ_SVH