`ifndef SBTX_TOP_CTRL_SEQ_LIB_SVH
`define SBTX_TOP_CTRL_SEQ_LIB_SVH

// =============================================================================
// Controller Agent LEGO-Block Sequence Library (runs on ctrl_seqr)
// =============================================================================
// Three small, reusable building blocks that cover ALL 30 VPlan tests without
// test-specific flags:
//   1. sbtx_ctrl_reset_seq      : Assert & release RST_n (optionally toggling inputs)
//   2. sbtx_ctrl_hold_seq       : Hold any (State, Send_Pattern, Progress_Stop) for N LCLKs
//   3. sbtx_ctrl_wait_event_seq : Hold ctrl pins until Pattern_Done_Synch or Ser_Done pulses
//
// All three inherit drive_ctrl_item() from sbtx_top_ctrl_base_seq (1 LCLK/call).
// =============================================================================

// -----------------------------------------------------------------------------
// LEGO Block 1: sbtx_ctrl_reset_seq
// -----------------------------------------------------------------------------
// Covers: Power-on reset (all tests), F01 reset default, 1.1 RESET silence,
//         and F02 mid-transaction async reset.
// -----------------------------------------------------------------------------
class sbtx_ctrl_reset_seq extends sbtx_top_ctrl_base_seq;
  `uvm_object_utils(sbtx_ctrl_reset_seq)

  // Configurable arguments 
  rand int unsigned rst_cycles           = 2;
  rand int unsigned post_rst_cycles      = 1;
  rand bit          send_pat_during_rst  = 1'b0; // 1'b1 for F01 active-input-during-reset
  rand bit          send_pat_after_rst   = 1'b0; // 1'b1 for 1.1 RESET silence check
  rand bit          prog_stop_during_rst = 1'b0;

  function new(string name = "sbtx_ctrl_reset_seq");
    super.new(name);
  endfunction

  virtual task body();
    repeat(rst_cycles)
      drive_ctrl_item(.RST_n(0), .State(RESET), .Send_Pattern(send_pat_during_rst), .Progress_Stop(prog_stop_during_rst));   
    repeat(post_rst_cycles)
      drive_ctrl_item(.RST_n(1), .State(RESET), .Send_Pattern(send_pat_after_rst), .Progress_Stop(0));   
  endtask
endclass


// -----------------------------------------------------------------------------
// LEGO Block 2: sbtx_ctrl_hold_seq
// -----------------------------------------------------------------------------
// Covers: 1.1 pre-SBINIT idle, 1.3 OOR repeat hold, 1.4/1.7 drop Send_Pattern,
//         1.8 8ms timeout hold, 1.9 exit SBINIT, F15/F16/F21 state switching,
//         and F27 Progress_Stop assert & release.
// -----------------------------------------------------------------------------
class sbtx_ctrl_hold_seq extends sbtx_top_ctrl_base_seq;
  `uvm_object_utils(sbtx_ctrl_hold_seq)

  // configurable data members 
  rand LTSM_state_e state         = ACTIVE; 
  rand bit          send_pattern  = 1'b0;
  rand bit          progress_stop = 1'b0;
  rand int unsigned cycles        = 10;

  function new(string name = "sbtx_ctrl_hold_seq");
    super.new(name);
  endfunction

  virtual task body();
    repeat(cycles) 
      drive_ctrl_item(.RST_n(1), .State(state), .Send_Pattern(send_pattern), .Progress_Stop(progress_stop));   
  endtask
endclass


// -----------------------------------------------------------------------------
// LEGO Block 3: sbtx_ctrl_wait_event_seq
// -----------------------------------------------------------------------------
// Covers: 1.2/F06/F07/1.9 waiting for Pattern_Done_Synch,
//         1.4/F09/F27/F28 waiting for Ser_Done.
// -----------------------------------------------------------------------------
class sbtx_ctrl_wait_event_seq extends sbtx_top_ctrl_base_seq;
  `uvm_object_utils(sbtx_ctrl_wait_event_seq)

  typedef enum {
    WAIT_PAT_DONE_SYNCH,
    WAIT_SER_DONE
  } ctrl_wait_ev_e;

  LTSM_state_e   state          = SBINIT;
  bit            send_pattern   = 1'b1;
  bit            progress_stop  = 1'b0;
  ctrl_wait_ev_e wait_event     = WAIT_PAT_DONE_SYNCH;
  int unsigned   timeout_cycles = 5000;

  // Useful output status the caller (vseq/test) can inspect after start() finishes
  bit            event_seen;
  int unsigned   waited_cycles;

  function new(string name = "sbtx_ctrl_wait_event_seq");
    super.new(name);
  endfunction

  virtual task body();
    sbtx_top_ctrl_sequence_item mon_item;
    event_seen    = 1'b0;
    waited_cycles = 0;

    while(p_sequencer.seqr_fifo.try_get(mon_item)); //drain the item in the seqr_fifo

    while(!event_seen && waited_cycles < timeout_cycles) begin
      drive_ctrl_item(.RST_n(1), .State(state), .Send_Pattern(send_pattern), .Progress_Stop(progress_stop));
      while(p_sequencer.seqr_fifo.try_get(mon_item)) begin
        if(wait_event == WAIT_PAT_DONE_SYNCH && mon_item.Pattern_Done_Synch === 1'b1)
          event_seen = 1'b1;
        if(wait_event == WAIT_SER_DONE && mon_item.Ser_Done === 1'b1)
          event_seen = 1'b1;
      end
      waited_cycles++;
    end

    if(!event_seen) 
      `uvm_error("CTRL_WAIT_SEQ", $sformatf("event %s wasn't seen @%0t",wait_event.name(), $realtime)) 
  endtask
endclass

`endif // SBTX_TOP_CTRL_SEQ_LIB_SVH
