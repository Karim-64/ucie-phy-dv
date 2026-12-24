`ifndef EG_VCHK_ISOLATION_SEQ_SVH
`define EG_VCHK_ISOLATION_SEQ_SVH

// Vchk_EN Isolation in Data-Lane Bring-Up & Inactive/Reserved States (Bug #4)
class eg_vchk_isolation_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_vchk_isolation_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_vchk_isolation_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [4:0] data_states[4] = '{
      _MBINIT_REVERSALMB, _MBINIT_REPAIRMB, _MBTRAIN_LINKSPEED, _MBTRAIN_DATAVREF
    };
    logic [4:0] inactive_states[6] = '{
      _LINKINIT, _TRAINERROR, _SBINIT, _PHYRETRAIN, _MBTRAIN_REPAIR, 5'b11111
    };

    send_reset(reset_cycles);

    // 1. Armed Data-Lane Bring-Up windows: Vchk_EN must remain 0 throughout
    foreach (data_states[i]) begin
      run_bringup_window(data_states[i], num_frames);
    end

    // 2. Inactive & Reserved states with Test_Resp = 1 then Valid = 11110000: all enables must stay 0
    foreach (inactive_states[i]) begin
      drive_cycles(1, .state(inactive_states[i]), .valid(1'b0));
      drive_cycle(.state(inactive_states[i]), .valid(1'b0), .tr(1'b1));
      drive_cycles(1, .state(inactive_states[i]), .valid(1'b0));
      send_valid_frames(inactive_states[i], 1);
    end

    // 3. Confirm Test_Resp pulsed in _LINKINIT does NOT arm subsequent _MBINIT_REPAIRVAL
    drive_cycle(.state(_LINKINIT), .valid(1'b0), .tr(1'b1));
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    send_valid_frames(_MBINIT_REPAIRVAL, 1);

    finish_drain();
  endtask
endclass

`endif // EG_VCHK_ISOLATION_SEQ_SVH
