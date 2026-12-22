interface Decoder_SBTX_demux_if #(
  parameter NC = 32
) (
  input wire logic clk
);
  // Localparams (not overridable; declared only here -- the package sees their values inlined)
  localparam BE_LENGTH = 8;
  localparam ADDR_LENGTH = 24;

  wire logic [1:0] sel;
  wire logic [2*NC-1:0] output_message;
  wire logic [2*NC-1:0] dout0;
  wire logic credit;

  clocking mon_cb @(posedge clk);
    // signals sampled by the monitor
    input  sel;
    input  output_message;
    input  dout0;
    input  credit;
  endclocking
endinterface : Decoder_SBTX_demux_if
