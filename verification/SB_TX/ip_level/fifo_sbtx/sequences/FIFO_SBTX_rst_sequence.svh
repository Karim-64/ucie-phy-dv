`ifndef FIFO_SBTX_RST_SEQUENCE_SVH
`define FIFO_SBTX_RST_SEQUENCE_SVH

class FIFO_SBTX_rst_sequence extends uvm_sequence #(FIFO_SBTX_sequence_item);
  `uvm_object_utils(FIFO_SBTX_rst_sequence)
  `uvm_declare_p_sequencer(FIFO_SBTX_sequencer)

  FIFO_SBTX_sequence_item req;

  function new(string name = "FIFO_SBTX_rst_sequence");
    super.new(name);
  endfunction

  task body();
  repeat(5) begin
    req = FIFO_SBTX_sequence_item::type_id::create("req");
      start_item(req);
      assert(req.randomize() with { rst_n == 0; }) else `uvm_error("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
  end
  endtask
endclass

`endif // FIFO_SBTX_RST_SEQUENCE_SVH
