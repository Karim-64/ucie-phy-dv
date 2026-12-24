`ifndef MBRX_TOP_IN_SEQ_ITEM_SVH
`define MBRX_TOP_IN_SEQ_ITEM_SVH

// Transaction-level top-level INPUT item produced once per completed test/chunk
// window by mbrx_top_in_tlm_assembler from purely black-box top-level inputs
// (en_gen_seqr, per_lane_seqr, err_thresh_seqr). Zero internal RTL signals used.
// In-progress items are dropped on reset (reset behavior is checked via SVA).
class mbrx_top_in_seq_item extends uvm_sequence_item;
  `uvm_object_utils(mbrx_top_in_seq_item)

  // Functionality tested & LTSM context for this accumulated window
  mbrx_op_e                          op_type             = OP_NONE;
  LTSM_states                        Opcode_Sync         = _RESET;

  // Effective black-box configuration active for this window (mid-test changes ignored):
  //   - eff_width_degrade  : All_Lanes after reset; updated on idle Width_Degrade_Update_Sync
  //   - eff_error_threshold: '0 after reset; latched on idle Test_Resp_mb_Sync
  logic [WIDTH_DEGRADE_LENGTH-1:0]   eff_width_degrade   = All_Lanes;
  logic [ERROR_THRESHOLD_LENGTH-1:0] eff_error_threshold = '0;

  // Number of MBCLK cycles accumulated (matches *_CYCLES parameter for op_type)
  int unsigned                       num_cycles          = 0;

  // Set on the first window emitted after a hardware/_RESET reset so the
  // scoreboard re-seeds its persistent LFSR23 model without emitting a reset item.
  bit                                after_reset         = 1'b0;

  // Accumulated pin-level streams over the full test/chunk window
  logic                              rvld_stream [$];
  logic [NUM_LANES-1:0]              rd_stream   [$];

  function new(string name = "mbrx_top_in_seq_item");
    super.new(name);
  endfunction

  virtual function void do_copy(uvm_object rhs);
    mbrx_top_in_seq_item rhs_;
    if (!$cast(rhs_, rhs))
      `uvm_fatal(get_type_name(), "do_copy cast failed")
    super.do_copy(rhs);
    this.op_type             = rhs_.op_type;
    this.Opcode_Sync         = rhs_.Opcode_Sync;
    this.eff_width_degrade   = rhs_.eff_width_degrade;
    this.eff_error_threshold = rhs_.eff_error_threshold;
    this.num_cycles          = rhs_.num_cycles;
    this.after_reset         = rhs_.after_reset;
    this.rvld_stream         = rhs_.rvld_stream;
    this.rd_stream           = rhs_.rd_stream;
  endfunction

  virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
    mbrx_top_in_seq_item rhs_;
    if (!$cast(rhs_, rhs)) return 1'b0;
    if (!super.do_compare(rhs, comparer)) return 1'b0;
    if ((this.op_type             != rhs_.op_type)             ||
        (this.Opcode_Sync         != rhs_.Opcode_Sync)         ||
        (this.eff_width_degrade   !== rhs_.eff_width_degrade)  ||
        (this.eff_error_threshold !== rhs_.eff_error_threshold)||
        (this.num_cycles          != rhs_.num_cycles)          ||
        (this.rvld_stream.size()  != rhs_.rvld_stream.size())  ||
        (this.rd_stream.size()    != rhs_.rd_stream.size()))
      return 1'b0;
    foreach (this.rvld_stream[i])
      if (this.rvld_stream[i] !== rhs_.rvld_stream[i]) return 1'b0;
    foreach (this.rd_stream[i])
      if (this.rd_stream[i] !== rhs_.rd_stream[i]) return 1'b0;
    return 1'b1;
  endfunction

  virtual function string convert2string();
    return $sformatf("[%s] state=%s wd=3'b%03b err_thresh=16'h%04h cycles=%0d (rvld=%0d, rd=%0d)",
                     op_type.name(), Opcode_Sync.name(), eff_width_degrade,
                     eff_error_threshold, num_cycles,
                     rvld_stream.size(), rd_stream.size());
  endfunction
endclass

`endif // MBRX_TOP_IN_SEQ_ITEM_SVH
