`ifndef SBTX_FIFO_STATUS_SVH
`define SBTX_FIFO_STATUS_SVH

class SBTX_fifo_status extends uvm_object;
  `uvm_object_utils(SBTX_fifo_status)

  int req_resp_in_fifo = 0;
  bit compl_in_fifo    = 0;
  int total_credits    = 32;

  function new(string name = "SBTX_fifo_status");
    super.new(name);
  endfunction
endclass

`endif // SBTX_FIFO_STATUS_SVH