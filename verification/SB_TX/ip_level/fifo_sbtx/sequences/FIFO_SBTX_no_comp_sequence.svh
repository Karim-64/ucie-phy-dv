`ifndef FIFO_SBTX_NO_COMP_SEQUENCE_SVH
`define FIFO_SBTX_NO_COMP_SEQUENCE_SVH

class FIFO_SBTX_no_comp_sequence extends uvm_sequence #(FIFO_SBTX_sequence_item);
  `uvm_object_utils(FIFO_SBTX_no_comp_sequence)
  `uvm_declare_p_sequencer(FIFO_SBTX_sequencer)

  FIFO_SBTX_sequence_item req;
  int num_txns = FIFO_DEPTH;

  function new(string name = "FIFO_SBTX_no_comp_sequence");
    super.new(name);
  endfunction

  task body();
    // Reset
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {rst_n == 0;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    repeat(num_txns) begin
      req = FIFO_SBTX_sequence_item::type_id::create("req");
      start_item(req);
      assert(req.randomize() with {rst_n == 1; comp_marker == 0;}) else `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end
  endtask
endclass

`endif // FIFO_SBTX_NO_COMP_SEQUENCE_SVH



`ifndef FIFO_SBTX_PRIORITY_SEQUENCE_SVH
`define FIFO_SBTX_PRIORITY_SEQUENCE_SVH

class FIFO_SBTX_priority_sequence extends uvm_sequence #(FIFO_SBTX_sequence_item);
  `uvm_object_utils(FIFO_SBTX_priority_sequence)
  `uvm_declare_p_sequencer(FIFO_SBTX_sequencer)

  FIFO_SBTX_sequence_item req;
  int num_txns = 20;

  function new(string name = "FIFO_SBTX_priority_sequence");
    super.new(name);
  endfunction

  task body();

    // Reset
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {rst_n == 0;})
      else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // PRELOAD: Write from lowest to highest priority

    // RAR
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      reg_acc_marker == 1;
      wr_en == 1;
      rd_en == 0;
    }) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // OTHER
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      reg_acc_marker == 0;
      comp_marker == 0;
      req_resp_marker == 0;
      wr_en == 1;
      rd_en == 0;
    }) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // REQ/RESP
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      req_resp_marker == 1;
      wr_en == 1;
      rd_en == 0;
    }) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // COMPLETION
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      comp_marker == 1;
      wr_en == 1;
      rd_en == 0;
    }) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);


    // Simultaneous READ and WRITE
    repeat(num_txns) begin
      req = FIFO_SBTX_sequence_item::type_id::create("req");
      start_item(req);
      assert(req.randomize() with {
        rst_n == 1;
        wr_en == 1;
        rd_en == 1;
      }) else `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

  endtask
endclass

`endif // FIFO_SBTX_PRIORITY_SEQUENCE_SVH


