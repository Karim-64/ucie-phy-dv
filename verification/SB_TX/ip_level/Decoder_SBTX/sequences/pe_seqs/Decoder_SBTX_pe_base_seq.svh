`ifndef DECODER_SBTX_PE_BASE_SEQ_SVH
`define DECODER_SBTX_PE_BASE_SEQ_SVH

class Decoder_SBTX_pe_base_seq extends uvm_sequence#(Decoder_SBTX_pe_sequence_item);
  `uvm_object_utils(Decoder_SBTX_pe_base_seq)
  `uvm_declare_p_sequencer(Decoder_SBTX_pe_sequencer)

  Decoder_SBTX_pe_sequence_item mon_item;
  Decoder_SBTX_pe_sequence_item req;

  function new(string name = "Decoder_SBTX_pe_base_seq");
    super.new(name);
  endfunction

  // Drive a single pe cycle using the already-fetched mon_item
  virtual task drive_pe_from_mon(logic d2d_resend_req = 1'b0);
    req = Decoder_SBTX_pe_sequence_item::type_id::create("req");
    start_item(req);
    req.d2d_en      = (mon_item != null) ? mon_item.d2d_en      : 1'b0;
    req.data_marker = (mon_item != null) ? mon_item.data_marker : 1'b0;
    req.comp_marker = (mon_item != null) ? mon_item.comp_marker : 1'b0;

    assert (req.randomize() with {
      d2d_resend_req == local::d2d_resend_req;
    }) else `uvm_fatal("PE_BASE_SEQ", "Randomization failed in drive_pe_from_mon")

    p_sequencer.seqr_aport.write(req);
    finish_item(req);
  endtask

  // Helper task to drive a single pe cycle and notify the pe monitor
  virtual task drive_pe_item(logic d2d_resend_req = 1'b0, bit wait_mon = 1'b1);
    if (wait_mon) begin
      p_sequencer.seqr_fifo.get(mon_item);
    end
    else begin
      mon_item = null;
    end

    drive_pe_from_mon(d2d_resend_req);
  endtask

  // Helper task to wait for d2d_en == 1 from decoder while keeping d2d_resend_req == 0
  virtual task wait_for_d2d_en(int max_wait_cycles = 1000);
    int wait_cnt = 0;
    p_sequencer.seqr_fifo.get(mon_item);
    while (mon_item.d2d_en !== 1'b1) begin
      if (wait_cnt++ >= max_wait_cycles)
        `uvm_fatal("PE_BASE_SEQ", "Timed out waiting for d2d_en == 1")

      drive_pe_from_mon(1'b0);
      p_sequencer.seqr_fifo.get(mon_item);
    end
  endtask

  virtual task body();
    // Drive Cycle 1 idle at t=0 (aligned with Control IF rst_n=0) without blocking on monitor
    drive_pe_item(.d2d_resend_req(1'b0), .wait_mon(1'b0));
    drive_pe_item(.d2d_resend_req(1'b0), .wait_mon(1'b1));
  endtask
endclass

`endif // DECODER_SBTX_PE_BASE_SEQ_SVH
