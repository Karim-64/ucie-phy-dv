`ifndef DECODER_SBTX_UIRB_BASE_SEQ_SVH
`define DECODER_SBTX_UIRB_BASE_SEQ_SVH

class Decoder_SBTX_uirb_base_seq extends uvm_sequence#(Decoder_SBTX_uirb_sequence_item);
  `uvm_object_utils(Decoder_SBTX_uirb_base_seq)
  `uvm_declare_p_sequencer(Decoder_SBTX_uirb_sequencer)

  Decoder_SBTX_uirb_sequence_item req;
  Decoder_SBTX_uirb_sequence_item mon_item;

  function new(string name = "Decoder_SBTX_uirb_base_seq");
    super.new(name);
  endfunction

  // Helper task to drive a single uirb cycle and notify the uirb monitor
  virtual task drive_uirb_item(
    logic            uirb_done = '0,
    logic [2*NC-1:0] uirb_resp = '0,
    bit              wait_mon  = 1'b1
  );
    if (wait_mon) begin
      p_sequencer.seqr_fifo.get(mon_item);
    end
    else begin
      mon_item = null;
    end

    req = Decoder_SBTX_uirb_sequence_item::type_id::create("req");
    start_item(req);

    req.uirb_be    = (mon_item != null) ? mon_item.uirb_be    : '0;
    req.uirb_wr_en = (mon_item != null) ? mon_item.uirb_wr_en : '0;
    req.uirb_rd_en = (mon_item != null) ? mon_item.uirb_rd_en : '0;
    req.uirb_addr  = (mon_item != null) ? mon_item.uirb_addr  : '0;
    req.uirb_data  = (mon_item != null) ? mon_item.uirb_data  : '0;

    assert (req.randomize() with {
      uirb_done == local::uirb_done;
      uirb_resp == local::uirb_resp;
    }) else `uvm_fatal("UIRB_BASE_SEQ", "Randomization failed in drive_uirb_item")

    p_sequencer.seqr_aport.write(req);
    finish_item(req);
  endtask

  // Helper task to drive N idle cycles on the uirb interface
  virtual task drive_uirb_idle(int cycles = 1, bit wait_mon = 1'b1);
    repeat (cycles) begin
      drive_uirb_item(.wait_mon(wait_mon));
      wait_mon = 1'b1; // any cycles after the first still sync to monitor
    end
  endtask

  // Helper task to wait for uirb_rd_en or uirb_wr_en from decoder
  virtual task wait_for_uirb_en(int max_wait_cycles = 1000);
    int wait_cnt = 0;
    p_sequencer.seqr_fifo.get(mon_item);
    while ((mon_item.uirb_rd_en !== 1'b1) && (mon_item.uirb_wr_en !== 1'b1)) begin
      if (wait_cnt++ >= max_wait_cycles)
        `uvm_fatal("UIRB_BASE_SEQ", "Timed out waiting for uirb_rd_en or uirb_wr_en == 1")

      req = Decoder_SBTX_uirb_sequence_item::type_id::create("req");
      start_item(req);
      req.uirb_be    = mon_item.uirb_be;
      req.uirb_wr_en = mon_item.uirb_wr_en;
      req.uirb_rd_en = mon_item.uirb_rd_en;
      req.uirb_addr  = mon_item.uirb_addr;
      req.uirb_data  = mon_item.uirb_data;
      assert (req.randomize() with {
        uirb_done == 1'b0;
      }) else `uvm_fatal("UIRB_BASE_SEQ", "Randomization failed in wait_for_uirb_en")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);

      p_sequencer.seqr_fifo.get(mon_item);
    end
  endtask

  virtual task body();
    // Drive Cycle 1 idle at t=0 (aligned with Control IF rst_n=0) without blocking on monitor
    drive_uirb_idle(.cycles(2), .wait_mon(1'b0));
  endtask
endclass

`endif // DECODER_SBTX_UIRB_BASE_SEQ_SVH
