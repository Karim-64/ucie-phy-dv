`ifndef FIFO_SBTX_SANITY_SEQUENCE_SVH
`define FIFO_SBTX_SANITY_SEQUENCE_SVH

// Without Data

class FIFO_SBTX_sanity_sequence extends uvm_sequence #(FIFO_SBTX_sequence_item);
  `uvm_object_utils(FIFO_SBTX_sanity_sequence)
  `uvm_declare_p_sequencer(FIFO_SBTX_sequencer)

  FIFO_SBTX_sequence_item req;

  function new(string name = "FIFO_SBTX_sanity_sequence");
    super.new(name);
  endfunction

  task body();
    // Initial RESET
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {rst_n == 0;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
    
    // COMPLETION MESSAGE
    // Write
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      comp_marker == 1; 
      data_marker == 0; 
      wr_en == 1; 
      rd_en == 0;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
    // Read
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      wr_en == 0; 
      rd_en == 1;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // REQ/RESP MESSAGE
    // Write
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      req_resp_marker == 1; 
      data_marker == 0; 
      wr_en == 1; 
      rd_en == 0;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
    // Read
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      wr_en == 0; 
      rd_en == 1;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // RAR MESSAGE
    // Write
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      reg_acc_marker == 1; 
      data_marker == 0; 
      wr_en == 1; 
      rd_en == 0;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
    // Read
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      wr_en == 0; 
      rd_en == 1;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // OTHER MESSAGE
    // Write
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      reg_acc_marker == 0; 
      comp_marker == 0; 
      req_resp_marker == 0; 
      data_marker == 0; 
      wr_en == 1; 
      rd_en == 0;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
    // Read
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      rst_n == 1;
      wr_en == 0; 
      rd_en == 1;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
  endtask
endclass

`endif // FIFO_SBTX_SANITY_SEQUENCE_SVH
