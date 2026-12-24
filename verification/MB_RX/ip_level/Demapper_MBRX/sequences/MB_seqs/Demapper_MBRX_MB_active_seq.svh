`ifndef DEMAPPER_MBRX_MB_ACTIVE_SEQ_SVH
`define DEMAPPER_MBRX_MB_ACTIVE_SEQ_SVH

class Demapper_MBRX_MB_active_seq extends Demapper_MBRX_MB_base_seq;
  `uvm_object_utils(Demapper_MBRX_MB_active_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_MB_sequencer)

  function new(string name = "Demapper_MBRX_MB_active_seq");
    super.new(name);
  endfunction

  virtual task body();
    bit pattern[6] = '{0, 1, 0, 1, 1, 0};
    logic [WIDTH_DEGRADE_LENGTH-1:0] widths[3] = '{3'b011, 3'b001, 3'b010};
    int unsigned chunk_gaps[3] = '{1, 3, 8};
    
    `uvm_info(get_type_name(), "Start Demapper active seq", UVM_LOW)
    foreach (widths[wi]) begin
      send_width_update(widths[wi], _MBTRAIN_REPAIR);
      foreach (pattern[i])
        send_chunk(.w(widths[wi]), .is_err(0), .chunk_gap(0));
    end

    `uvm_info(get_type_name(), "Start Demapper error-chunk seq", UVM_LOW)
    
    foreach (widths[wi]) begin
      send_width_update(widths[wi], _MBTRAIN_REPAIR);
      foreach (pattern[i])
        send_chunk(.w(widths[wi]), .is_err(pattern[i]), .chunk_gap(0));
    end

    `uvm_info(get_type_name(), "Start Demapper gap-sweep seq", UVM_LOW)

    foreach (widths[wi]) begin
    send_width_update(widths[wi], _MBTRAIN_REPAIR);
      for (int d = 0; d <= 3; d++)
        foreach (chunk_gaps[gi])
          send_chunk(.w(widths[wi]), .chunk_gap(chunk_gaps[gi]));
    end

    `uvm_info(get_type_name(), "Start Demapper zero-gap back-to-back seq", UVM_LOW)

    apply_width_update(3'b011, _MBTRAIN_REPAIR);

    repeat (5) begin
      send_chunk(.w(3'b011), .chunk_gap(0));
      // immediately raise Valid_Detected for the NEXT chunk on the very
      // next cycle after the previous result -- the thesis's minimum
      // observed spacing (~3 cycles) is deliberately violated here.
      drive_mb_item(.valid_detected(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b011));
    end

    // one more full chunk normally to flush the last Valid_Detected pulse
    send_chunk(.w(3'b011), .with_vd(0), .chunk_gap(3));

    repeat(4) begin
      drive_mb_item(.valid_detected(1'b1), .deser_done(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b011));
      repeat(7) drive_mb_item(.deser_done(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b011));
    end

    idle(.n(100));
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_ACTIVE_SEQ_SVH