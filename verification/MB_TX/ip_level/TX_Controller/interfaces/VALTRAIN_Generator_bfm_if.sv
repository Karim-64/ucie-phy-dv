interface VALTRAIN_Generator_bfm_if(input logic clk);
  wire logic VALTRAIN_EN;
  wire logic Done_1;

  clocking monitor_cb @(posedge clk);
    input VALTRAIN_EN;
    input Done_1;
  endclocking
endinterface
