`ifndef BYTE_MAPPER_SUBSCRIBER_SVH
`define BYTE_MAPPER_SUBSCRIBER_SVH

class Byte_Mapper_subscriber extends uvm_subscriber #(Byte_Mapper_sequence_item);
  `uvm_component_utils(Byte_Mapper_subscriber)

  Byte_Mapper_sequence_item cov_tr;

  typedef enum {DC_ALL0, DC_ALL1, DC_ALT, DC_HALF, DC_RANDOM} data_class_e;
  data_class_e data_class;      // chunk data class, set when EN rises

  // previous-clock values (monitor must send one item per clock)
  bit       have_prev, en_prev;
  bit [1:0] width_prev;
  bit [7:0] data_prev [64];

  // flags set in write() just before sampling
  bit en_rise, en_fall;
  bit data_changed;      // data changed while EN stays high
  bit width_chg_en_low;  // width changed while EN = 0 (a change with EN = 1 is illegal)
  bit lanes_lo_used, lanes_hi_used;

  // all 0, all 1, alternating (AA/55), half-split (one half all 0), X, or random
  function data_class_e classify(Byte_Mapper_sequence_item t);
    bit z_lo = 1, z_hi = 1, f = 1, a = 1, b = 1;
    for (int i = 0; i < 64; i++) begin
      if (t.lp_data_Synch[i] !== 8'hFF) f = 0;
      if (t.lp_data_Synch[i] !== 8'hAA) a = 0;
      if (t.lp_data_Synch[i] !== 8'h55) b = 0;
      if (i <  32 && t.lp_data_Synch[i] !== 8'h00) z_lo = 0;
      if (i >= 32 && t.lp_data_Synch[i] !== 8'h00) z_hi = 0;
    end
    if (z_lo && z_hi) return DC_ALL0;
    if (f)            return DC_ALL1;
    if (a || b)       return DC_ALT;
    if (z_lo || z_hi) return DC_HALF;
    return DC_RANDOM;
  endfunction

  covergroup Byte_Mapper_cg;
    option.per_instance = 1;

    // idle / disabled / full / half width
    cp_en    : coverpoint cov_tr.BYTE_MAP_EN;
    cp_width : coverpoint cov_tr.width_degrade_LTSM_Synch {
      bins w00 = {2'b00};  bins low = {2'b01};  bins up = {2'b10};  bins full = {2'b11};
    }
    cx_en_x_width : cross cp_en, cp_width;

    // which half of the lanes carries data
    cp_lanes_lo : coverpoint lanes_lo_used { bins zero = {0}; bins used = {1}; }
    cp_lanes_hi : coverpoint lanes_hi_used { bins zero = {0}; bins used = {1}; }
    cx_width_x_lanes : cross cp_width, cp_lanes_lo, cp_lanes_hi {
      ignore_bins w00_any_lane_used = binsof(cp_width.w00) &&
                                      (binsof(cp_lanes_lo.used) || binsof(cp_lanes_hi.used));
      ignore_bins low_hi_used       = binsof(cp_width.low) && binsof(cp_lanes_hi.used);
      ignore_bins up_lo_used        = binsof(cp_width.up)  && binsof(cp_lanes_lo.used);
    }

    // data values (at EN rise)
    cp_data_class   : coverpoint data_class iff (en_rise);
    cx_width_x_data : cross cp_width, cp_data_class iff (en_rise);

    // control signals
    cp_valid : coverpoint cov_tr.Valid { bins zero = {0}; bins on = {8'h0F}; bins other = default; }
    cp_vld_ser_en  : coverpoint cov_tr.VLD_SER_EN;
    cp_lane_ser_en : coverpoint cov_tr.LANE_SER_EN;
    cp_done2       : coverpoint cov_tr.Done_2;
    cx_width_x_done2 : cross cp_width, cp_done2 {
      ignore_bins w00_done2 = binsof(cp_width.w00) && binsof(cp_done2) intersect {1};
    }

    // mid-chunk events and sequencing
    cp_en_rise     : coverpoint en_rise          { bins seen = {1}; }
    cp_en_fall     : coverpoint en_fall          { bins seen = {1}; }
    cp_data_change : coverpoint data_changed     { bins seen = {1}; }
    cp_width_chg   : coverpoint width_chg_en_low { bins seen = {1}; }
  endgroup : Byte_Mapper_cg

  function new(string name = "Byte_Mapper_subscriber", uvm_component parent = null);
    super.new(name, parent);
    Byte_Mapper_cg = new();
  endfunction : new

  function void write(Byte_Mapper_sequence_item t);
    if (t == null) begin
      `uvm_error("BYTE_MAPPER_COV", "Received a null transaction")
      return;
    end
    cov_tr = t;

    lanes_lo_used = 0;  lanes_hi_used = 0;
    for (int i = 0; i < 8;  i++) if (t.Lanes[i] !== 8'h00) lanes_lo_used = 1;
    for (int i = 8; i < 16; i++) if (t.Lanes[i] !== 8'h00) lanes_hi_used = 1;

    en_rise = ( t.BYTE_MAP_EN && !en_prev);
    en_fall = (!t.BYTE_MAP_EN &&  en_prev);
    if (en_rise) data_class = classify(t);

    data_changed = 0;  width_chg_en_low = 0;
    if (have_prev) begin
      if (t.BYTE_MAP_EN && en_prev)
        for (int i = 0; i < 64; i++)
          if (t.lp_data_Synch[i] !== data_prev[i]) data_changed = 1;
      width_chg_en_low = (!t.BYTE_MAP_EN && !en_prev &&
                          t.width_degrade_LTSM_Synch !== width_prev);
    end

    Byte_Mapper_cg.sample();

    have_prev  = 1;
    en_prev    = t.BYTE_MAP_EN;
    width_prev = t.width_degrade_LTSM_Synch;
    for (int i = 0; i < 64; i++) data_prev[i] = t.lp_data_Synch[i];
  endfunction : write

endclass : Byte_Mapper_subscriber

`endif // BYTE_MAPPER_SUBSCRIBER_SVH
