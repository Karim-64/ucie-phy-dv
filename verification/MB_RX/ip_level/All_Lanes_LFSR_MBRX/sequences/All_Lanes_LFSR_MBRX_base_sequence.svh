`ifndef ALL_LANES_LFSR_MBRX_BASE_SEQUENCE_SVH
`define ALL_LANES_LFSR_MBRX_BASE_SEQUENCE_SVH

// ---------------------------------------------------------------------------
//  All_Lanes_LFSR_MBRX_base_sequence
//  Lean base sequence providing reusable item/burst driving helpers.
//  Every finish_item(req) / `uvm_do_with(req, ...) is immediately followed by
//  p_sequencer.seqr_aport.write(req).
// ---------------------------------------------------------------------------
class All_Lanes_LFSR_MBRX_base_sequence extends uvm_sequence #(All_Lanes_LFSR_MBRX_sequence_item);
  `uvm_object_utils(All_Lanes_LFSR_MBRX_base_sequence)
  `uvm_declare_p_sequencer(All_Lanes_LFSR_MBRX_sequencer)

  // All 6 UCIe MBTRAIN LFSR pattern-generation states
  static const LTSM_states MBTRAIN_LFSR_STATES [0:5] = '{
    _MBTRAIN_DATAVREF,
    _MBTRAIN_DATATRAINCENTER1,
    _MBTRAIN_DATATRAINVREF,
    _MBTRAIN_RXDESKEW,
    _MBTRAIN_DATATRAINCENTER2,
    _MBTRAIN_LINKSPEED
  };

  // Non-LFSR states (SBINIT, MBINIT & VAL* states)
  static const LTSM_states NON_LFSR_STATES [0:5] = '{
    _SBINIT,
    _MBINIT_REPAIRVAL,
    _MBINIT_REVERSALMB,
    _MBINIT_REPAIRMB,
    _MBTRAIN_VALVREF,
    _MBTRAIN_SPEEDIDLE
  };

  function new(string name = "All_Lanes_LFSR_MBRX_base_sequence");
    super.new(name);
  endfunction

  // Drive a single deterministic cycle
  task drive_item(
    input logic                 rst_n,
    input LTSM_states           opcode,
    input logic                 en,
    input logic                 sel_3,
    input logic [NUM_LANES-1:0] data_in
  );
    req = All_Lanes_LFSR_MBRX_sequence_item::type_id::create("req");
    start_item(req);
    req.RST_n        = rst_n;
    req.Opcode_Synch = opcode;
    req.EN           = en;
    req.SEL_3        = sel_3;
    req.Data_In      = data_in;
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
  endtask

  // Drive a single cycle with randomized Data_In (respects soft corner dist)
  task drive_rand_item(
    input logic       rst_n,
    input LTSM_states opcode,
    input logic       en,
    input logic       sel_3
  );
    `uvm_do_with(req, {
      RST_n        == rst_n;
      Opcode_Synch == opcode;
      EN           == en;
      SEL_3        == sel_3;
    })
    p_sequencer.seqr_aport.write(req);
  endtask

  // Reusable async reset + optional post-reset idle cycles
  task do_reset(
    input int unsigned rst_cycles      = 3,
    input int unsigned post_idle       = 1,
    input LTSM_states  opcode          = _RESET
  );
    for (int unsigned i = 0; i < rst_cycles; i++)
      drive_item(1'b0, opcode, 1'b0, 1'b0, 16'h0000);
    for (int unsigned i = 0; i < post_idle; i++)
      drive_item(1'b1, opcode, 1'b0, 1'b0, 16'h0000);
  endtask

  // Reusable N-cycle burst with optional pre-idle settling cycle(s)
  // Set fixed_data = 1'b1 to hold Data_In == const_data, or 1'b0 for random Data_In.
  task do_burst(
    input LTSM_states           opcode,
    input logic                 en,
    input logic                 sel_3,
    input int unsigned          num_cycles,
    input int unsigned          pre_idle_cycles = 0,
    input bit                   fixed_data      = 1'b0,
    input logic [NUM_LANES-1:0] const_data      = 16'h0000
  );
    for (int unsigned i = 0; i < pre_idle_cycles; i++)
      drive_item(1'b1, opcode, 1'b0, 1'b0, 16'h0000);

    for (int unsigned i = 0; i < num_cycles; i++) begin
      if (fixed_data)
        drive_item(1'b1, opcode, en, sel_3, const_data);
      else
        drive_rand_item(1'b1, opcode, en, sel_3);
    end
  endtask

  task body();
  endtask
endclass

`endif // ALL_LANES_LFSR_MBRX_BASE_SEQUENCE_SVH
