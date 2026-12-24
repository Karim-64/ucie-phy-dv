`ifndef DEMAPPER_MBRX_MB_NON_ACTIVE_SEQ_SVH
`define DEMAPPER_MBRX_MB_NON_ACTIVE_SEQ_SVH

// Deser_Done pulses arrive while LTSM_State != _ACTIVE -> WR_Control
// must stay disabled (no writes, no words in the FIFO).
class Demapper_MBRX_MB_non_active_seq extends Demapper_MBRX_MB_base_seq;
  `uvm_object_utils(Demapper_MBRX_MB_non_active_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_MB_sequencer)

  function new(string name = "Demapper_MBRX_MB_non_active_seq");
    super.new(name);
  endfunction

  virtual task body();
    LTSM_states states[3] = '{_RESET, _MBINIT_REPAIRVAL, _MBTRAIN_VALVREF};
    `uvm_info(get_type_name(), "Start Demapper non-active seq", UVM_LOW)

    foreach (states[i]) begin
      repeat (8)
        drive_mb_item(.deser_done(1'b1), .ltsm_state(states[i]));
      idle(.n(4), .st(states[i]));
    end
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_NON_ACTIVE_SEQ_SVH