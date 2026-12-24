
`ifndef DATA_SYNC_RA_MBRX_FAST_IDLE_WAIT_SEQUENCE_SVH
`define DATA_SYNC_RA_MBRX_FAST_IDLE_WAIT_SEQUENCE_SVH

class fast_idle_wait_seq extends uvm_sequence #(data_sync_ra_mbrx_sequence_item);
  `uvm_object_param_utils(fast_idle_wait_seq)
  `uvm_declare_p_sequencer(data_sync_ra_mbrx_sequencer)

  rand int wait_cycles;

  constraint c_wait {
    soft wait_cycles == 4;
  }

  function new(string name = "fast_idle_wait_seq");
    super.new(name);
  endfunction

  virtual task body();
    data_sync_ra_mbrx_sequence_item req;

    repeat (wait_cycles) begin
      req = data_sync_ra_mbrx_sequence_item::type_id::create("req_idle");

      start_item(req);
      assert(req.randomize() with {
        fast_reset == 1'b1;
        Req_Src    == 1'b0;
      });
      finish_item(req);

      p_sequencer.seqr_aport.write(req);
    end
  endtask

endclass

`endif // DATA_SYNC_RA_MBRX_FAST_IDLE_WAIT_SEQUENCE_SVH
