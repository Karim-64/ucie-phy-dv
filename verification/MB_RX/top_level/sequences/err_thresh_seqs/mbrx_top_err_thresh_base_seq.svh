`ifndef MBRX_TOP_ERR_THRESH_BASE_SEQ_SVH
`define MBRX_TOP_ERR_THRESH_BASE_SEQ_SVH

class mbrx_top_err_thresh_base_seq extends uvm_sequence #(mbrx_top_err_thresh_seq_item);
  `uvm_object_utils(mbrx_top_err_thresh_base_seq)
  `uvm_declare_p_sequencer(mbrx_top_err_thresh_sequencer)

  function new(string name = "mbrx_top_err_thresh_base_seq");
    super.new(name);
  endfunction

  // Matched-Pair Rule (@(drv_cb) at bottom of driver):
  //   start_item -> assign/randomize -> p_sequencer.seqr_aport.write(req) -> finish_item.
  //   Keeps 1 seq_item per LCLK cycle with zero scoreboard offset.
  virtual task drive_threshold(input logic [Universal_pkg::ERROR_THRESHOLD_LENGTH-1:0] thresh);
    mbrx_top_err_thresh_seq_item req;
    req = mbrx_top_err_thresh_seq_item::type_id::create("req");
    start_item(req);
    if (!req.randomize() with { req.Error_Threshold == thresh; })
      `uvm_fatal(get_type_name(), "Randomization failed in drive_threshold")
    p_sequencer.seqr_aport.write(req);
    finish_item(req);
  endtask

  // Guardrail #6: trail active sequences with an idle/default cycle
  virtual task drive_idle(input int unsigned n = 1);
    repeat (n) drive_threshold('0);
  endtask

  virtual task body();
    // TODO: Implement Error_Threshold stimulus sequence
    drive_idle(1);
  endtask
endclass

`endif // MBRX_TOP_ERR_THRESH_BASE_SEQ_SVH
