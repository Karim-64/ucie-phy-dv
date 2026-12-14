interface PerLaneID_Generator_bfm_if(input logic clk);
  wire logic perlaneid_en;
  wire logic done_3;

  clocking monitor_cb @(posedge clk);
    input perlaneid_en;
    input done_3;
  endclocking
endinterface
