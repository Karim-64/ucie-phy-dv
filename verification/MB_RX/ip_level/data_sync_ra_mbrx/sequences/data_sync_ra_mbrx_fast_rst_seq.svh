`ifndef DATA_SYNC_RA_MBRX_FAST_RESET_SEQUENCE_SVH
`define DATA_SYNC_RA_MBRX_FAST_RESET_SEQUENCE_SVH


class fast_reset_seq  extends uvm_sequence #(data_sync_ra_mbrx_sequence_item );
  `uvm_object_param_utils(fast_reset_seq )
  `uvm_declare_p_sequencer(data_sync_ra_mbrx_sequencer)

  rand int hold_cycles;
  constraint c_hold { soft hold_cycles ==1; }

  function new(string name = "fast_reset_seq");
    super.new(name);
  endfunction

  virtual task body();
    data_sync_ra_mbrx_sequence_item  req = data_sync_ra_mbrx_sequence_item ::type_id::create("req");
    repeat(hold_cycles)begin
      req = data_sync_ra_mbrx_sequence_item ::type_id::create("req");
      start_item(req);
      assert(req.randomize() with {fast_reset==1'b0;});
      finish_item(req);     
      p_sequencer.seqr_aport.write(req);
    end
    req = data_sync_ra_mbrx_sequence_item ::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {fast_reset==1'b1;});
    finish_item(req);     
    p_sequencer.seqr_aport.write(req);

  endtask


endclass
  `endif // DATA_SYNC_RA_MBRX_FAST_RESET_SEQUENCE_SVH
