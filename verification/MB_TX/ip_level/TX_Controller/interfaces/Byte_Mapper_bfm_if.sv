interface Byte_Mapper_bfm_if(input logic clk);
  wire logic byte_map_en;
  wire logic [1:0] width_degrade_LTSM_Synch;
  wire logic done_2;

  clocking monitor_cb @(posedge clk);
    input byte_map_en;
    input width_degrade_LTSM_Synch;
    input done_2;
  endclocking
endinterface
