`ifndef SBTX_TOP_D2D_SEQ_LIB_SVH
`define SBTX_TOP_D2D_SEQ_LIB_SVH

// =============================================================================
// D2D / RDI Agent LEGO-Block Sequence Library (runs on wr_control_seqr)
// =============================================================================
// Three small, reusable building blocks in the LCLK domain:
//   1. sbtx_d2d_idle_seq       : Drive N idle beats (lp_cfg_vld = 0)
//   2. sbtx_d2d_single_pkt_seq : Send ONE directed/constrained packet (great for F20/F22/F23/F25)
//   3. sbtx_d2d_traffic_seq    : Send N constrained-random packets respecting fifo_status limits
//
// All three inherit drive_cycle(), send_packet(), & drain_pipeline() from
// wr_control_sbtx_base_sequence.
// =============================================================================

// -----------------------------------------------------------------------------
// LEGO Block 1: sbtx_d2d_idle_seq
// -----------------------------------------------------------------------------
// Covers: Power-on bus init & pipeline flush.
// -----------------------------------------------------------------------------
class sbtx_d2d_idle_seq extends wr_control_sbtx_base_sequence;
  `uvm_object_utils(sbtx_d2d_idle_seq)

  rand int unsigned cycles = 10;

  function new(string name = "sbtx_d2d_idle_seq");
    super.new(name);
  endfunction

  virtual task body();
    // TODO 1: Call drain_pipeline(cycles); (or repeat(cycles) drive_cycle(1'b1, 1'b0, '0);)
  endtask
endclass


// -----------------------------------------------------------------------------
// LEGO Block 2: sbtx_d2d_single_pkt_seq
// -----------------------------------------------------------------------------
// Covers: F20 (exact Local RAR -> Remote RAR -> Req/Resp -> Comp order),
//         F22/F23 (targeted 2-phase D2D packet for Priority_Lock collision),
//         and F25 (aligning credit events).
// -----------------------------------------------------------------------------
class sbtx_d2d_single_pkt_seq extends wr_control_sbtx_base_sequence;
  `uvm_object_utils(sbtx_d2d_single_pkt_seq)

  rand sb_opcode_e  opcode        = SB_MSG_NO_DATA;
  rand bit          is_remote_rar = 1'b1; // 0 = Local RAR (dstid[2]=0), 1 = Remote RAR (dstid[2]=1)
  rand bit          inject_cp_err = 1'b0;
  rand bit          inject_dp_err = 1'b0;
  rand int unsigned idle_after    = 0;

  function new(string name = "sbtx_d2d_single_pkt_seq");
    super.new(name);
  endfunction

  virtual task body();
    wr_control_sbtx_sequence_item#(NC) pkt;

    // TODO 1: Create `pkt = wr_control_sbtx_sequence_item#(NC)::type_id::create("pkt");`

    // TODO 2: Randomize `pkt` with inline constraints using `local::`:
    //   - pkt.use_raw_opcode  == 1'b0;
    //   - pkt.opcode          == local::opcode;
    //   - if (pkt.opcode inside {rar_packets}) pkt.dstid[2] == local::is_remote_rar;
    //   - pkt.inject_cp_err   == local::inject_cp_err;
    //   - pkt.inject_dp_err   == local::inject_dp_err;
    //   - pkt.num_idle_cycles == local::idle_after;

    // TODO 3: Call `send_packet(pkt);`
  endtask
endclass


// -----------------------------------------------------------------------------
// LEGO Block 3: sbtx_d2d_traffic_seq
// -----------------------------------------------------------------------------
// Covers: F10 (all 13 opcodes), F11 (back-to-back), F12 (parity/UIE),
//         F13 (illegal opcodes), F14 (corrupt comp), F15-F19, F24, F30.
// -----------------------------------------------------------------------------
class sbtx_d2d_traffic_seq extends wr_control_sbtx_base_sequence;
  `uvm_object_utils(sbtx_d2d_traffic_seq)

  int unsigned num_pkts         = 20;
  bit          allow_local_rar  = 1'b1;
  bit          allow_remote_rar = 1'b1;
  bit          allow_msg        = 1'b1;
  bit          allow_comp       = 1'b1;
  bit          allow_illegal_op = 1'b0;
  int unsigned min_idle_cycles  = 0;
  int unsigned max_idle_cycles  = 4;
  int unsigned cp_err_pct       = 0;
  int unsigned dp_err_pct       = 0;
  int unsigned drain_cycles     = 5;

  function new(string name = "sbtx_d2d_traffic_seq");
    super.new(name);
  endfunction

  virtual task body();
    // TODO 1: Track `bit last_was_comp = 1'b0;` so two completions never enter
    //         FIFO_SBTX back-to-back (UCIe Sync FIFO limit: <=1 comp, <=2 req/resp).

    // TODO 2: Loop `num_pkts` times:
    //   a) Compute `allow_comp_now = allow_comp && !fifo_status.compl_in_fifo && !last_was_comp;`
    //      and     `allow_req_resp_now = (fifo_status.req_resp_in_fifo < 2);`
    //   b) Create & randomize `wr_control_sbtx_sequence_item#(NC)` with inline constraints
    //      for opcode classes, local/remote RAR `dstid[2]`, idle bounds, and error %.
    //      (Tip: You can compare your solution with `sbtx_top_d2d_cfg_seq.svh`!)
    //   c) Call `send_packet(pkt);` and update `last_was_comp`.

    // TODO 3: Call `drain_pipeline(drain_cycles);`
  endtask
endclass

`endif // SBTX_TOP_D2D_SEQ_LIB_SVH
