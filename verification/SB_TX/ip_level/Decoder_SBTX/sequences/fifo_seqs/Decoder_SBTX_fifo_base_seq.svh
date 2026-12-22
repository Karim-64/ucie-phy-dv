`ifndef DECODER_SBTX_FIFO_BASE_SEQ_SVH
`define DECODER_SBTX_FIFO_BASE_SEQ_SVH

class Decoder_SBTX_fifo_base_seq extends uvm_sequence#(Decoder_SBTX_fifo_sequence_item);
  `uvm_object_utils(Decoder_SBTX_fifo_base_seq)
  `uvm_declare_p_sequencer(Decoder_SBTX_fifo_sequencer)

  Decoder_SBTX_fifo_sequence_item mon_item;
  Decoder_SBTX_fifo_sequence_item req;

  function new(string name = "Decoder_SBTX_fifo_base_seq");
    super.new(name);
  endfunction

  // Helper task to drive a single fifo cycle; set wait_mon=0 only for the t=0 initial cycle
  virtual task drive_fifo_item(
    logic empty_flag = '0,
    logic [2*NC-1:0] interface_message = '0,
    logic data_marker_out = '0,
    logic reg_acc_marker_out = '0,
    logic reg_acc_data_marker_out = '0,
    logic comp_marker_out = '0,
    logic rd_ack = '0,
    bit   wait_mon = 1'b1
  );
    if (wait_mon) begin
      p_sequencer.seqr_fifo.get(mon_item);
    end
    else begin
      mon_item = null;
    end

    req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
    start_item(req);
    req.rd_en = (mon_item != null) ? mon_item.rd_en : 1'b0;

    assert (req.randomize() with {
      empty_flag              == local::empty_flag;
      interface_message       == local::interface_message;
      data_marker_out         == local::data_marker_out;
      reg_acc_marker_out      == local::reg_acc_marker_out;
      reg_acc_data_marker_out == local::reg_acc_data_marker_out;
      comp_marker_out         == local::comp_marker_out;
      rd_ack                  == local::rd_ack;
    }) else `uvm_fatal("FIFO_BASE_SEQ", "Randomization failed in drive_fifo_item")

    p_sequencer.seqr_aport.write(req);
    finish_item(req);
  endtask

  // Helper task to drive N idle cycles on the fifo interface
  virtual task drive_fifo_idle(int cycles = 1, bit wait_mon = 1'b1);
    repeat (cycles) begin
      drive_fifo_item(.empty_flag(1'b1), .wait_mon(wait_mon));
      wait_mon = 1'b1; // any cycles after the first still sync to monitor
    end
  endtask

  // Helper task to wait for rd_en from decoder
  virtual task wait_for_rd_en(int max_wait_cycles = 50);
    int wait_cnt = 0;
    p_sequencer.seqr_fifo.get(mon_item);
    while (mon_item.rd_en !== 1'b1) begin
      if (wait_cnt++ >= max_wait_cycles)
        `uvm_fatal("FIFO_BASE_SEQ", "Timed out waiting for rd_en == 1")

      req = Decoder_SBTX_fifo_sequence_item::type_id::create("req");
      start_item(req);
      req.rd_en = mon_item.rd_en;
      assert (req.randomize() with {
        empty_flag == 1'b0;
        is_data_payload == 1'b0;
      }) else `uvm_fatal("FIFO_BASE_SEQ", "Randomization failed in wait_for_rd_en")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);

      p_sequencer.seqr_fifo.get(mon_item);
    end
  endtask

  virtual task body();
    // Drive Cycle 1 idle immediately at t=0 (aligned with Control IF rst_n=0)
    drive_fifo_idle(.cycles(2),.wait_mon(1'b0));
  endtask
endclass

`endif // DECODER_SBTX_FIFO_BASE_SEQ_SVH