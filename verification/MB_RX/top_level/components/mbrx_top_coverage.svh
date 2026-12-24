`ifndef MBRX_TOP_COVERAGE_SVH
`define MBRX_TOP_COVERAGE_SVH

`uvm_analysis_imp_decl(_tcov_in)
`uvm_analysis_imp_decl(_tcov_out)

// Top-level functional coverage collector fed by top_in_tlm_assembler & top_out_tlm_assembler.
class mbrx_top_coverage extends uvm_component;
  `uvm_component_utils(mbrx_top_coverage)

  uvm_analysis_imp_tcov_in  #(mbrx_top_in_seq_item,  mbrx_top_coverage) top_in_imp;
  uvm_analysis_imp_tcov_out #(mbrx_top_out_seq_item, mbrx_top_coverage) top_out_imp;

  mbrx_top_in_seq_item  in_item;
  mbrx_top_out_seq_item out_item;

  // TODO: Replace/extend covergroups with full MB_RX verification plan crosses
  covergroup cg_top_in;
    option.per_instance = 1;
    cp_op_type: coverpoint in_item.op_type;
    cp_opcode:  coverpoint in_item.Opcode_Sync;
    cp_width:   coverpoint in_item.eff_width_degrade;
  endgroup

  covergroup cg_top_out;
    option.per_instance = 1;
    cp_pl_valid:   coverpoint out_item.pl_valid;
    cp_pl_error:   coverpoint out_item.pl_error;
    cp_mb_rx_done: coverpoint out_item.mb_rx_done;
    cp_detec_succ: coverpoint out_item.detec_succ;
    cp_vfe:        coverpoint out_item.valid_frame_error;
    cp_cmp_done:   coverpoint out_item.Comparison_Done;
  endgroup

  function new(string name = "mbrx_top_coverage", uvm_component parent = null);
    super.new(name, parent);
    cg_top_in  = new();
    cg_top_out = new();
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    top_in_imp  = new("top_in_imp",  this);
    top_out_imp = new("top_out_imp", this);
    in_item     = mbrx_top_in_seq_item::type_id::create("in_item");
    out_item    = mbrx_top_out_seq_item::type_id::create("out_item");
  endfunction

  virtual function void write_tcov_in(mbrx_top_in_seq_item t);
    in_item = t;
    // TODO: Gate sampling on reset/protocol conditions
    cg_top_in.sample();
  endfunction

  virtual function void write_tcov_out(mbrx_top_out_seq_item t);
    out_item = t;
    // TODO: Gate sampling on reset/protocol conditions
    cg_top_out.sample();
  endfunction
endclass

`endif // MBRX_TOP_COVERAGE_SVH
