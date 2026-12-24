interface Decoder_SBTX_fifo_if #(
  parameter NC = 32
) (
  input wire logic            clk,
  input wire logic            rd_en,
  inout wire logic            empty_flag,
  inout wire logic [2*NC-1:0] interface_message,
  inout wire logic            data_marker_out,
  inout wire logic            reg_acc_marker_out,
  inout wire logic            reg_acc_data_marker_out,
  inout wire logic            comp_marker_out,
  inout wire logic            rd_ack
);
  // Localparams (not overridable; declared only here -- the package sees their values inlined)
  localparam BE_LENGTH = 8;
  localparam ADDR_LENGTH = 24;

  clocking drv_cb @(posedge clk);
    // signals driven by the driver
    output empty_flag;
    output interface_message;
    output data_marker_out;
    output reg_acc_marker_out;
    output reg_acc_data_marker_out;
    output comp_marker_out;
    output rd_ack;
    // input rd_en;
  endclocking

  clocking mon_cb @(posedge clk);
    // signals sampled by the monitor
    input  rd_en;
    input  empty_flag;
    input  interface_message;
    input  data_marker_out;
    input  reg_acc_marker_out;
    input  reg_acc_data_marker_out;
    input  comp_marker_out;
    input  rd_ack;
  endclocking
endinterface : Decoder_SBTX_fifo_if
