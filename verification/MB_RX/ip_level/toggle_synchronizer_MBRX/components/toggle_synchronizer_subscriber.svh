`ifndef TOGGLE_SYNCHRONIZER_SUBSCRIBER_SVH
`define TOGGLE_SYNCHRONIZER_SUBSCRIBER_SVH

`include "toggle_synchronizer_decls.svh"

class toggle_synchronizer_subscriber extends uvm_component;
  `uvm_component_utils(toggle_synchronizer_subscriber)

  uvm_analysis_imp_fast #(toggle_synchronizer_fast_sequence_item, toggle_synchronizer_subscriber) fast_imp;
  uvm_analysis_imp_slow #(toggle_synchronizer_slow_sequence_item, toggle_synchronizer_subscriber) slow_imp;

  toggle_synchronizer_fast_sequence_item fast_tr;
  toggle_synchronizer_slow_sequence_item slow_tr;

  covergroup fast_cg;
    option.per_instance = 1;
    cp_f_rst_n  : coverpoint fast_tr.f_rst_n;
    cp_event_in : coverpoint fast_tr.event_in;
  endgroup

  covergroup slow_cg;
    option.per_instance = 1;
    cp_s_rst_n   : coverpoint slow_tr.s_rst_n;
    cp_event_out : coverpoint slow_tr.event_out;
  endgroup

  function new(string name = "toggle_synchronizer_subscriber", uvm_component parent = null);
    super.new(name, parent);
    fast_cg = new();
    slow_cg = new();
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    fast_imp = new("fast_imp", this);
    slow_imp = new("slow_imp", this);
  endfunction : build_phase

  function void write_fast(toggle_synchronizer_fast_sequence_item t);
    if (t == null) begin
      `uvm_error("TOGGLE_SYNC_COV", "Received a null fast transaction")
      return;
    end
    fast_tr = t;
    fast_cg.sample();
  endfunction

  function void write_slow(toggle_synchronizer_slow_sequence_item t);
    if (t == null) begin
      `uvm_error("TOGGLE_SYNC_COV", "Received a null slow transaction")
      return;
    end
    slow_tr = t;
    slow_cg.sample();
  endfunction

endclass : toggle_synchronizer_subscriber

`endif // TOGGLE_SYNCHRONIZER_SUBSCRIBER_SVH
