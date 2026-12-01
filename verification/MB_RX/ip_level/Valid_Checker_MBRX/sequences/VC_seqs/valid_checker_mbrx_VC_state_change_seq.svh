`ifndef VALID_CHECKER_MBRX_VC_ACTIVE_STATE_CHANGE_SEQ_SVH
`define VALID_CHECKER_MBRX_VC_ACTIVE_STATE_CHANGE_SEQ_SVH

class valid_checker_mbrx_VC_active_state_change_seq extends valid_checker_mbrx_VC_base_seq;
  `uvm_object_utils(valid_checker_mbrx_VC_active_state_change_seq)

  function new(string name = "valid_checker_mbrx_VC_active_state_change_seq");
    super.new(name);
  endfunction

  virtual task change_state(LTSM_states from_st, LTSM_states to_st);
    send_n_frames(from_st, 2, -1, -1, 3'b011);
    send_n_frames(to_st, 2, -1, -1, 3'b011);
    send_chunk(3'b011);
  endtask

  virtual task body();
    `uvm_info(get_type_name(), "LTSM_State change mid-test (EN stays high) - all transitions", UVM_LOW)

    enter_ltsm_reset();

    change_state(_ACTIVE, _MBINIT_REPAIRVAL);
    change_state(_ACTIVE, _MBTRAIN_VALVREF);
    change_state(_MBINIT_REPAIRVAL, _ACTIVE);
    change_state(_MBTRAIN_VALVREF, _ACTIVE);
    change_state(_MBINIT_REPAIRVAL,  _MBTRAIN_VALTRAINCENTER);
    change_state(_MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF);
    change_state(_ACTIVE, _SBINIT);
    change_state(_ACTIVE, _RESET);

    drive_vc_idle(2);
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VC_ACTIVE_STATE_CHANGE_SEQ_SVH