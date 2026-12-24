
`ifndef DATA_SYNC_RA_MBRX_FAST_REQ_HOLD_SEQUENCE_SVH
`define DATA_SYNC_RA_MBRX_FAST_REQ_HOLD_SEQUENCE_SVH

class fast_req_hold_seq extends uvm_sequence #(data_sync_ra_mbrx_sequence_item);
  `uvm_object_param_utils(fast_req_hold_seq)
  `uvm_declare_p_sequencer(data_sync_ra_mbrx_sequencer)

  rand logic [15:0] data_val;
  rand int hold_cycles;

  constraint c_hold { soft hold_cycles inside {[8:14]}; }

  function new(string name = "fast_req_hold_seq");
    super.new(name);
  endfunction

  virtual task body();
    data_sync_ra_mbrx_sequence_item req;

    repeat(hold_cycles) begin
      req = data_sync_ra_mbrx_sequence_item::type_id::create("req");

      start_item(req);
      assert(req.randomize() with {
        fast_reset == 1'b1;
        Req_Src    == 1'b1;
        fast_data  == local::data_val;
      });
      finish_item(req);

      p_sequencer.seqr_aport.write(req);
    end

    // Deassert Req_Src after holding it high.
    req = data_sync_ra_mbrx_sequence_item::type_id::create("req");

    start_item(req);
    assert(req.randomize() with {
      fast_reset == 1'b1;
      Req_Src    == 1'b0;
      fast_data  == local::data_val;
    });
    finish_item(req);

    p_sequencer.seqr_aport.write(req);

  endtask

endclass

`endif // DATA_SYNC_RA_MBRX_FAST_REQ_HOLD_SEQUENCE_SVH
