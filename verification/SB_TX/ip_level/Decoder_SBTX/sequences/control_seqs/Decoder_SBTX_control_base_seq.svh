`ifndef DECODER_SBTX_CONTROL_BASE_SEQ_SVH
`define DECODER_SBTX_CONTROL_BASE_SEQ_SVH

class Decoder_SBTX_control_base_seq extends uvm_sequence#(Decoder_SBTX_control_sequence_item);
  `uvm_object_utils(Decoder_SBTX_control_base_seq)
  `uvm_declare_p_sequencer(Decoder_SBTX_control_sequencer)

  Decoder_SBTX_control_sequence_item mon_item;

  function new(string name = "Decoder_SBTX_control_base_seq");
    super.new(name);
  endfunction

  // Helper task to drive a single control cycle and notify the control monitor
  virtual task drive_control_item(logic rst_n = 1'b1, logic [2:0] state = '0, logic progress_stop = '0, bit wait_mon = 1'b0);
    Decoder_SBTX_control_sequence_item m_item;
    logic _rst_n = rst_n;
    logic [2:0] _state = state;
    logic _progress_stop = progress_stop;

    if (wait_mon) begin
      p_sequencer.seqr_fifo.get(mon_item);
    end

    m_item = Decoder_SBTX_control_sequence_item::type_id::create("m_item");
    start_item(m_item);
    assert (m_item.randomize() with {
      rst_n         == _rst_n;
      state         == _state;
      progress_stop == _progress_stop;
    }) else `uvm_fatal("CONTROL_BASE_SEQ", "Randomization failed in drive_control_item")
    p_sequencer.seqr_aport.write(m_item);
    finish_item(m_item);
  endtask

  // Helper task to drive N idle cycles on the control interface
  virtual task drive_control_idle(int cycles = 1, bit wait_mon = 1'b0);
    repeat (cycles) begin
      drive_control_item(.wait_mon(wait_mon));
    end
  endtask

  virtual task reset(int unsigned cycles = 1, bit wait_mon = 1'b0);
    repeat (cycles) begin
      if (wait_mon) begin
        p_sequencer.seqr_fifo.get(mon_item);
      end
      req = Decoder_SBTX_control_sequence_item::type_id::create("req");
      start_item(req);
      assert (req.randomize() with {
        rst_n == 1'b0;
      }) else `uvm_fatal("CONTROL_BASE_SEQ", "Randomization failed in reset")
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
      Decoder_SBTX_fifo_sequence_item::reset_history();
      Decoder_SBTX_pe_sequence_item::reset_history();
      Decoder_SBTX_uirb_sequence_item::reset_history();
    end
  endtask

  virtual task body();
    reset(.cycles(1), .wait_mon(1'b0));
    drive_control_item(.rst_n(1'b1), .state(RESET), .progress_stop(1'b0), .wait_mon(1'b1));
  endtask
endclass

`endif // DECODER_SBTX_CONTROL_BASE_SEQ_SVH
