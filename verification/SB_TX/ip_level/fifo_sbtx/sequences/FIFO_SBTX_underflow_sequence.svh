`ifndef FIFO_SBTX_UNDERFLOW_SEQUENCE_SVH
`define FIFO_SBTX_UNDERFLOW_SEQUENCE_SVH

class FIFO_SBTX_underflow_sequence extends uvm_sequence #(FIFO_SBTX_sequence_item);
  `uvm_object_utils(FIFO_SBTX_underflow_sequence)
  `uvm_declare_p_sequencer(FIFO_SBTX_sequencer)

  FIFO_SBTX_sequence_item req;

  function new(string name = "FIFO_SBTX_underflow_sequence");
    super.new(name);
  endfunction

  task body();
    // Reset
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {rst_n == 0;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // Read immediately after reset
    repeat(2) begin
      req = FIFO_SBTX_sequence_item::type_id::create("req");
      start_item(req);
      assert(req.randomize() with {
        rst_n == 1;
        wr_en == 0;
        rd_en == 1;
        }) else `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // Write once
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      wr_en == 1;
      rd_en == 0;
      data_marker == 0;
      }) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // Read twice (the written message + one more read when empty)
    repeat(2) begin
      req = FIFO_SBTX_sequence_item::type_id::create("req");
      start_item(req);
      assert(req.randomize() with {
        rst_n == 1;
        wr_en == 0;
        rd_en == 1;
        }) else `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // Simultaneous read and write on an empty fifo
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      wr_en == 1;
      rd_en == 1;
      }) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
  endtask
endclass

`endif // FIFO_SBTX_UNDERFLOW_SEQUENCE_SVH
