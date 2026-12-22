interface Decoder_SBTX_uirb_if #(
  parameter NC = 32
) (
  input wire logic clk
);
  // Localparams (not overridable; declared only here -- the package sees their values inlined)
  localparam BE_LENGTH = 8;
  localparam ADDR_LENGTH = 24;

  wire logic [BE_LENGTH-1:0] uirb_be;
  wire logic uirb_wr_en;
  wire logic uirb_rd_en;
  wire logic [ADDR_LENGTH-1:0] uirb_addr;
  wire logic uirb_done;
  wire logic [2*NC-1:0] uirb_resp;
  wire logic [2*NC-1:0] uirb_data;

  clocking drv_cb @(posedge clk);
    // signals driven by the driver
    output uirb_done;
    output uirb_resp;
  endclocking

  clocking mon_cb @(posedge clk);
    // signals sampled by the monitor
    input  uirb_be;
    input  uirb_wr_en;
    input  uirb_rd_en;
    input  uirb_addr;
    input  uirb_done;
    input  uirb_resp;
    input  uirb_data;
  endclocking
endinterface : Decoder_SBTX_uirb_if
