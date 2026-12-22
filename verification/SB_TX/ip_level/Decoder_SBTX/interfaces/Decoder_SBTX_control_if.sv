interface Decoder_SBTX_control_if #(
  parameter NC = 32
) (
  input wire logic clk
);
  // Localparams (not overridable; declared only here -- the package sees their values inlined)
  localparam BE_LENGTH = 8;
  localparam ADDR_LENGTH = 24;

  wire logic rst_n;
  wire logic [2:0] state;
  wire logic progress_stop;

  clocking drv_cb @(posedge clk);
    // signals driven by the driver
    output rst_n;
    output state;
    output progress_stop;
  endclocking

  clocking mon_cb @(posedge clk);
    // signals sampled by the monitor
    input  rst_n;
    input  state;
    input  progress_stop;
  endclocking
endinterface : Decoder_SBTX_control_if
