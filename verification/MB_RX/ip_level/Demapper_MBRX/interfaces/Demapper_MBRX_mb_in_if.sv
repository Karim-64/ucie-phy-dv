interface Demapper_MBRX_mb_in_if #(
  parameter W_D_SIZE = 128,
  parameter R_D_SIZE_Bytes = 64
) (
  input wire logic CLK
);
  import Universal_pkg::*;

  wire logic r_rst_n;
  wire logic [W_D_SIZE-1:0] ip_bytes;
  wire logic valid_detected;
  wire logic width_degrade_update;
  wire logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade;
  wire logic valid_frame_err;
  wire logic dete_succ;
  wire logic deser_done;
  LTSM_states ltsm_state;
  wire logic o_full;

  clocking drv_cb @(posedge CLK);
    // signals driven by the driver
    output r_rst_n;
    output ip_bytes;
    output valid_detected;
    output width_degrade_update;
    output width_degrade;
    output valid_frame_err;
    output dete_succ;
    output deser_done;
    output ltsm_state;
  endclocking

  clocking mon_cb @(posedge CLK);
    // signals sampled by the monitor
    input  r_rst_n;
    input  ip_bytes;
    input  valid_detected;
    input  width_degrade_update;
    input  width_degrade;
    input  valid_frame_err;
    input  dete_succ;
    input  deser_done;
    input  ltsm_state;
    input  o_full;
  endclocking
endinterface : Demapper_MBRX_mb_in_if
