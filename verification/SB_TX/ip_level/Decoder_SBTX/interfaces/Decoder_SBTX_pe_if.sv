interface Decoder_SBTX_pe_if #(
  parameter NC = 32
) (
  input wire logic clk
);
  // Localparams (not overridable; declared only here -- the package sees their values inlined)
  localparam BE_LENGTH = 8;
  localparam ADDR_LENGTH = 24;

  wire logic data_marker;
  wire logic comp_marker;
  wire logic d2d_en;
  wire logic d2d_resend_req;

  clocking drv_cb @(posedge clk);
    // signals driven by the driver
    output d2d_resend_req;
  endclocking

  clocking mon_cb @(posedge clk);
    // signals sampled by the monitor
    input  data_marker;
    input  comp_marker;
    input  d2d_en;
    input  d2d_resend_req;
  endclocking
endinterface : Decoder_SBTX_pe_if
