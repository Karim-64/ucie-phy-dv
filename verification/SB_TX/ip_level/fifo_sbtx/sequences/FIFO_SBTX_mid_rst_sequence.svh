`ifndef FIFO_SBTX_MID_RST_SEQUENCE_SVH
`define FIFO_SBTX_MID_RST_SEQUENCE_SVH

class FIFO_SBTX_mid_rst_sequence extends uvm_sequence #(FIFO_SBTX_sequence_item);
  `uvm_object_utils(FIFO_SBTX_mid_rst_sequence)
  `uvm_declare_p_sequencer(FIFO_SBTX_sequencer)

  FIFO_SBTX_sequence_item req;

  int num_txns = 15;

  function new(string name = "FIFO_SBTX_mid_rst_sequence");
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
        repeat(num_txns) begin
          req = FIFO_SBTX_sequence_item::type_id::create("req");
          start_item(req);
          assert(req.randomize() with {
            rst_n == 1;
            comp_marker == 0;
            req_resp_marker == 0;
            })
            else `uvm_error("SEQ", "Randomization failed")
          finish_item(req);
          p_sequencer.seqr_aport.write(req);
        end

        // Mid Reset
        req = FIFO_SBTX_sequence_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {rst_n == 0;}) else `uvm_error("SEQ", "Randomization failed")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);

        repeat(num_txns) begin
          req = FIFO_SBTX_sequence_item::type_id::create("req");
          start_item(req);
          assert(req.randomize() with {
            rst_n == 1;
            comp_marker == 0;
            req_resp_marker == 0;
            })
            else `uvm_error("SEQ", "Randomization failed")
          finish_item(req);
          p_sequencer.seqr_aport.write(req);
        end
    end
  endtask
endclass

`endif // FIFO_SBTX_MID_RST_SEQUENCE_SVH
