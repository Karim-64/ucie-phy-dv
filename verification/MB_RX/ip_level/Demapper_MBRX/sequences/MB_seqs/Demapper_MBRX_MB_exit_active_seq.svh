`ifndef DEMAPPER_MBRX_MB_EXIT_ACTIVE_SEQ_SVH
`define DEMAPPER_MBRX_MB_EXIT_ACTIVE_SEQ_SVH

// Corner case: LTSM_State leaves _ACTIVE mid-chunk (no reset involved).
// back_reg / FSM state in WR_Control must not leak into the next
// clean chunk once ACTIVE resumes.
class Demapper_MBRX_MB_exit_active_seq extends Demapper_MBRX_MB_base_seq;
  `uvm_object_utils(Demapper_MBRX_MB_exit_active_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_MB_sequencer)

  function new(string name = "Demapper_MBRX_MB_exit_active_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Start Demapper exit-active seq", UVM_LOW)

    drive_mb_item(.valid_detected(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b011));
    repeat (2)
      drive_mb_item(.deser_done(1'b1), .ltsm_state(_ACTIVE), .width_degrade(3'b011));

    idle(.n(6), .st(_MBTRAIN_VALVREF), .w(3'b011));
    idle(.n(2), .st(_ACTIVE), .w(3'b011));

    send_chunk(.w(3'b011));
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_EXIT_ACTIVE_SEQ_SVH