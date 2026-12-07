`ifndef FIFO_SBTX_header_DATA_ATOMICITY_SEQUENCE_SVH
`define FIFO_SBTX_header_DATA_ATOMICITY_SEQUENCE_SVH

class FIFO_SBTX_header_data_atomicity_sequence extends uvm_sequence #(FIFO_SBTX_sequence_item);
  `uvm_object_utils(FIFO_SBTX_header_data_atomicity_sequence)
  `uvm_declare_p_sequencer(FIFO_SBTX_sequencer)

  FIFO_SBTX_sequence_item req;

  function new(string name = "FIFO_SBTX_header_data_atomicity_sequence");
    super.new(name);
  endfunction

  task body();
    // Reset
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {rst_n == 0;}) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
    repeat(10) begin
      // Reg acc with data
      req = FIFO_SBTX_sequence_item::type_id::create("req");
      start_item(req);
      assert(req.randomize() with {
        rst_n == 1;
        wr_en == 1;
        rd_en == 0;
        reg_acc_marker == 1;
        data_marker == 1;
        }) else `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);    

      // Data cycle
      req = FIFO_SBTX_sequence_item::type_id::create("req");
      start_item(req);
      assert(req.randomize() with {
        rst_n == 1;
        wr_en == 1;
        rd_en == 0;
        }) else `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);  

      // Read header simultaneous with req_resp write
      req = FIFO_SBTX_sequence_item::type_id::create("req");
      start_item(req);
      assert(req.randomize() with {
        rst_n == 1;
        wr_en == 1;
        rd_en == 1;
        req_resp_marker == 1;
        }) else `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);   

      // Read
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
    end
  endtask
endclass

`endif // FIFO_SBTX_header_DATA_ATOMICITY_SEQUENCE_SVH
