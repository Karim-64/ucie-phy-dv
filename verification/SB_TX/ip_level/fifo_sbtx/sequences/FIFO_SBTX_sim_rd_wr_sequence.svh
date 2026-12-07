`ifndef FIFO_SBTX_SIM_RD_WR_sequence_SVH
`define FIFO_SBTX_SIM_RD_WR_sequence_SVH

class FIFO_SBTX_sim_rd_wr_sequence extends uvm_sequence #(FIFO_SBTX_sequence_item);
  `uvm_object_utils(FIFO_SBTX_sim_rd_wr_sequence)
  `uvm_declare_p_sequencer(FIFO_SBTX_sequencer)

  FIFO_SBTX_sequence_item req;
  int num_txns = 30;

  function new(string name = "FIFO_SBTX_concurrent_sequence");
    super.new(name);
  endfunction

  task body();
    // Reset
    req = FIFO_SBTX_sequence_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with { rst_n == 0; }) else `uvm_error("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // Pre-fill partially
    repeat(5) begin
      req = FIFO_SBTX_sequence_item::type_id::create("req");
      start_item(req);
      assert(req.randomize() with { rst_n == 1; wr_en == 1; rd_en == 0; }) 
        else `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // Concurrent Write & Read Stream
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

`endif // FIFO_SBTX_SIM_RD_WR_sequence_SVH
