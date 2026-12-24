
`ifndef DATA_SYNC_RA_MBRX_FAST_REQ_PULSE_SEQUENCE_SVH
`define DATA_SYNC_RA_MBRX_FAST_REQ_PULSE_SEQUENCE_SVH

class fast_req_pulse_seq extends uvm_sequence #(data_sync_ra_mbrx_sequence_item);
  `uvm_object_param_utils(fast_req_pulse_seq)
  `uvm_declare_p_sequencer(data_sync_ra_mbrx_sequencer)

  rand logic [15:0] data_val;
  rand bit          mutate_next_cycle;

  constraint c_mutate_default {
    soft mutate_next_cycle == 1'b0;
  }

  function new(string name = "fast_req_pulse_seq");
    super.new(name);
  endfunction

  virtual task body();
    data_sync_ra_mbrx_sequence_item req;

    // Assert Req_Src for one fast-clock cycle.
    req = data_sync_ra_mbrx_sequence_item::type_id::create("req_assert");
    start_item(req);
    assert(req.randomize() with {
      fast_reset == 1'b1;
      Req_Src    == 1'b1;
      fast_data  == local::data_val;
    }) else `uvm_fatal("REQ_SEQ", "Failed to randomize request assertion")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // De-assert Req_Src and optionally change fast_data.
    req = data_sync_ra_mbrx_sequence_item::type_id::create("req_deassert");
    start_item(req);
    assert(req.randomize() with {
      fast_reset == 1'b1;
      Req_Src    == 1'b0;
      fast_data  == (local::mutate_next_cycle ?
                     ~local::data_val : local::data_val);
    }) else `uvm_fatal("REQ_SEQ", "Failed to randomize request deassertion")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
  endtask

endclass
`endif
