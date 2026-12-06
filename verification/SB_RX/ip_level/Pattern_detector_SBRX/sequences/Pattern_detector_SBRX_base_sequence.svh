`ifndef PATTERN_DETECTOR_SBRX_BASE_SEQUENCE_SVH
`define PATTERN_DETECTOR_SBRX_BASE_SEQUENCE_SVH

class Pattern_detector_SBRX_base_sequence extends uvm_sequence #(Pattern_detector_SBRX_sequence_item);
  `uvm_object_utils(Pattern_detector_SBRX_base_sequence)
  `uvm_declare_p_sequencer(Pattern_detector_SBRX_sequencer)

  logic [DATA_WIDTH-1:0] valid_pattern = 64'h5555_5555_5555_5555;
  logic [4:0] opcode  = 5'b10010;
  logic [2:0] dstid   = 3'b110;
  logic [7:0] msgcode = 8'h91;
  logic [3:0] result  = 4'b0001;
  int i;

  Pattern_detector_SBRX_sequence_item req;

  function new(string name = "Pattern_detector_SBRX_base_sequence");
    super.new(name);
  endfunction

  task send_item_direct(logic rstn, logic [DATA_WIDTH-1:0] data_in, logic valid);
    Pattern_detector_SBRX_sequence_item item;
    item = Pattern_detector_SBRX_sequence_item::type_id::create("item");
    start_item(item);
    item.constraint_mode(0);
    if (!item.randomize() with {
       sb_sys_rst      == rstn;
       pattern_data_in == data_in;
       data_valid      == valid;
     }) `uvm_error("SEQ", "Randomization failed")
    finish_item(item);
    p_sequencer.seqr_aport.write(item);
  endtask

  task send_SBINIT_out_of_Reset(logic rstn, logic valid);
    Pattern_detector_SBRX_sequence_item item;
    item = Pattern_detector_SBRX_sequence_item::type_id::create("item");
    start_item(item);
    item.constraint_mode(0);
    if (!item.randomize() with {
       sb_sys_rst                      == rstn;
       pattern_data_in[4:0]            == opcode;
       pattern_data_in[13:5]           == 9'h000;
       pattern_data_in[21:14]          == msgcode;
       pattern_data_in[28:22]          == 7'h00;
       pattern_data_in[31:29]          == 3'b010;
       pattern_data_in[39:32]          == 8'h00;
       pattern_data_in[43:40]          == result;
       pattern_data_in[55:44]          == 12'h000;
       pattern_data_in[58:56]          == dstid;
       pattern_data_in[61:59]          == 3'b000;
       pattern_data_in[62]             == (^pattern_data_in[61:0]);
       pattern_data_in[63]             == 1'b0;
       data_valid                      == valid;
     }) `uvm_error("SEQ", "Randomization failed")
    finish_item(item);
    p_sequencer.seqr_aport.write(item);
  endtask

  virtual task body();
    // Base sequence provides common constants and helper tasks.
    // Category-specific sequences extend this class and override body().
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_BASE_SEQUENCE_SVH
