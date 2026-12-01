`ifndef VALID_CHECKER_MBRX_VSEQ_SVH
`define VALID_CHECKER_MBRX_VSEQ_SVH

class valid_checker_mbrx_vseq extends uvm_sequence#(uvm_sequence_item);
  `uvm_object_utils(valid_checker_mbrx_vseq)
  `uvm_declare_p_sequencer(valid_checker_mbrx_vseqr)

  valid_checker_mbrx_VC_rst_seq            vc_rst_seq;
  valid_checker_mbrx_VC_active_chunk_seq   vc_active_chunk_seq;
  valid_checker_mbrx_VC_active_enable_then_drop_seq vc_active_enable_then_drop_seq;
  valid_checker_mbrx_VC_width_degrade_seq  vc_width_degrade_seq;
  valid_checker_mbrx_VC_repairval_seq      vc_repairval_seq;
  valid_checker_mbrx_VC_mbtrain_seq        vc_mbtrain_seq;
  vc_idle_states_and_reset_seq             vc_idle_states_and_reset_seq_inst;
  valid_checker_mbrx_VC_active_state_change_seq vc_active_state_change_seq;
  valid_checker_mbrx_VC_random_seq         vc_random_seq;

  function new(string name = "valid_checker_mbrx_vseq");
    super.new(name);
  endfunction

  task body();
    if (p_sequencer.VC_seqr == null)
      `uvm_fatal("VALID_CHECKER_MBRX_VSEQ", "VC_seqr is null")

    vc_rst_seq           = valid_checker_mbrx_VC_rst_seq::type_id::create("vc_rst_seq");
    vc_active_chunk_seq  = valid_checker_mbrx_VC_active_chunk_seq::type_id::create("vc_active_chunk_seq");
    vc_active_enable_then_drop_seq = valid_checker_mbrx_VC_active_enable_then_drop_seq::type_id::create("vc_active_enable_then_drop_seq");
    vc_width_degrade_seq = valid_checker_mbrx_VC_width_degrade_seq::type_id::create("vc_width_degrade_seq");
    vc_repairval_seq     = valid_checker_mbrx_VC_repairval_seq::type_id::create("vc_repairval_seq");
    vc_mbtrain_seq       = valid_checker_mbrx_VC_mbtrain_seq::type_id::create("vc_mbtrain_seq");
    vc_idle_states_and_reset_seq_inst = vc_idle_states_and_reset_seq::type_id::create("vc_idle_states_and_reset_seq_inst");
    vc_active_state_change_seq = valid_checker_mbrx_VC_active_state_change_seq::type_id::create("vc_active_state_change_seq");
    vc_random_seq        = valid_checker_mbrx_VC_random_seq::type_id::create("vc_random_seq");

    `uvm_info("VALID_CHECKER_MBRX_VSEQ", "Starting CAT-01..CAT-07 VC sequences", UVM_LOW)

    vc_rst_seq.start(p_sequencer.VC_seqr);
    vc_active_chunk_seq.start(p_sequencer.VC_seqr);
    vc_active_enable_then_drop_seq.start(p_sequencer.VC_seqr);
    vc_width_degrade_seq.start(p_sequencer.VC_seqr);
    vc_repairval_seq.start(p_sequencer.VC_seqr);
    vc_mbtrain_seq.start(p_sequencer.VC_seqr);
    vc_idle_states_and_reset_seq_inst.start(p_sequencer.VC_seqr);
    vc_active_state_change_seq.start(p_sequencer.VC_seqr);
    vc_random_seq.start(p_sequencer.VC_seqr);

    `uvm_info("VALID_CHECKER_MBRX_VSEQ", "All Verification Scenarios Completed.", UVM_LOW)
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VSEQ_SVH
