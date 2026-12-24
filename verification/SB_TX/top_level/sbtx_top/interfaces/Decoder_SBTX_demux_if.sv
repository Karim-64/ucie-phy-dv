interface Decoder_SBTX_demux_if #(
  parameter NC = 32
) (
  input wire logic            clk,
  input wire logic [1:0]      sel,
  input wire logic [2*NC-1:0] output_message,
  input wire logic [2*NC-1:0] dout0,
  input wire logic            credit
);
  // Localparams (not overridable; declared only here -- the package sees their values inlined)
  localparam BE_LENGTH = 8;
  localparam ADDR_LENGTH = 24;

  clocking mon_cb @(posedge clk);
    // signals sampled by the monitor
    input  sel;
    input  output_message;
    input  dout0;
    input  credit;
  endclocking
endinterface : Decoder_SBTX_demux_if
