`ifndef ENABLE_GENERATOR_MBRX_BASE_SEQUENCE_SVH
`define ENABLE_GENERATOR_MBRX_BASE_SEQUENCE_SVH

class Enable_Generator_MBRX_base_sequence extends uvm_sequence #(Enable_Generator_MBRX_sequence_item);
  `uvm_object_utils(Enable_Generator_MBRX_base_sequence)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  // Common configurable parameters (overridable by derived sequences or tests)
  int unsigned reset_cycles = 2;
  int unsigned idle_cycles  = 2;
  int unsigned num_frames   = 2;

  function new(string name = "Enable_Generator_MBRX_base_sequence");
    super.new(name);
  endfunction

  // Helper: true for the 4 VALID_TRAIN states (terminated by Detec_succ | Valid_Frame_Error)
  function bit is_valid_train_state(logic [4:0] st);
    return (st inside {_MBINIT_REPAIRVAL, _MBTRAIN_VALVREF, _MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF});
  endfunction

  // Drive a single clock cycle and publish the item to the monitor
  virtual task drive_cycle(
    logic       rst_n = 1'b1,
    logic [4:0] state = _RESET,
    logic       valid = 1'b0,
    logic [2:0] wd    = 3'b011,
    logic       wdu   = 1'b0,
    logic       tr    = 1'b0,
    logic       cd    = 1'b0,
    logic       vfe   = 1'b0,
    logic       ds    = 1'b0
  );
    Enable_Generator_MBRX_sequence_item req;
    req = Enable_Generator_MBRX_sequence_item::type_id::create("req");
    start_item(req);
    req.RST_n                = rst_n;
    req.LTSM_State           = state;
    req.Valid                = valid;
    req.Width_Degrade        = wd;
    req.Width_Degrade_Update = wdu;
    req.Test_Resp            = tr;
    req.Comparison_Done      = cd;
    req.Valid_Frame_Error    = vfe;
    req.Detec_succ           = ds;
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
  endtask

  // Drive constant pin values for n cycles
  virtual task drive_cycles(
    int unsigned n,
    logic        rst_n = 1'b1,
    logic [4:0]  state = _RESET,
    logic        valid = 1'b0,
    logic [2:0]  wd    = 3'b011,
    logic        wdu   = 1'b0,
    logic        tr    = 1'b0,
    logic        cd    = 1'b0,
    logic        vfe   = 1'b0,
    logic        ds    = 1'b0
  );
    repeat (n) drive_cycle(rst_n, state, valid, wd, wdu, tr, cd, vfe, ds);
  endtask

  // Assert active-low hardware reset for n cycles (optionally randomizing all other inputs)
  virtual task send_reset(int unsigned n = 2, bit randomize_inputs = 1'b0);
    if (!randomize_inputs) begin
      drive_cycles(n, .rst_n(1'b0), .state(_RESET), .valid(1'b0), .wd(3'b011));
    end else begin
      repeat (n) begin
        Enable_Generator_MBRX_sequence_item req;
        req = Enable_Generator_MBRX_sequence_item::type_id::create("req");
        start_item(req);
        if (!req.randomize() with { RST_n == 1'b0; })
          `uvm_fatal(get_type_name(), "Randomization failed during send_reset")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end
    end
  endtask

  // Drive n 8-UI valid framing patterns (MSB first, default 11110000)
  virtual task send_valid_frames(
    logic [4:0]  state,
    int unsigned frames  = 2,
    logic [2:0]  wd      = 3'b011,
    logic [7:0]  pattern = 8'b1111_0000
  );
    repeat (frames) begin
      for (int i = 7; i >= 0; i--) begin
        drive_cycle(.state(state), .valid(pattern[i]), .wd(wd));
      end
    end
  endtask

  // Pulse Test_Resp for 1 cycle and wait idle_after cycles in a Bring-Up state
  virtual task arm_bringup(
    logic [4:0]  state,
    int unsigned idle_after = 2,
    logic [2:0]  wd         = 3'b011
  );
    drive_cycle(.state(state), .valid(1'b0), .wd(wd), .tr(1'b1));
    drive_cycles(idle_after, .state(state), .valid(1'b0), .wd(wd));
  endtask

  // Pulse Width_Degrade_Update for 1 cycle
  virtual task update_width(
    logic [4:0] state,
    logic [2:0] wd,
    logic       valid = 1'b0,
    logic       ds    = 1'b0,
    logic       vfe   = 1'b0,
    logic       cd    = 1'b0
  );
    drive_cycle(.state(state), .valid(valid), .wd(wd), .wdu(1'b1), .cd(cd), .vfe(vfe), .ds(ds));
  endtask

  // Run a complete Bring-Up test window (idle -> arm -> frames -> category-specific termination)
  virtual task run_bringup_window(
    logic [4:0]  state,
    int unsigned frames    = 2,
    bit          use_error = 1'b0,
    logic [2:0]  wd        = 3'b011,
    logic [7:0]  pattern   = 8'b1111_0000
  );
    drive_cycles(1, .state(state), .valid(1'b0), .wd(wd));
    arm_bringup(state, idle_cycles, wd);
    send_valid_frames(state, frames, wd, pattern);
    if (is_valid_train_state(state))
      drive_cycle(.state(state), .valid(1'b0), .wd(wd), .vfe(use_error), .ds(!use_error));
    else
      drive_cycle(.state(state), .valid(1'b0), .wd(wd), .cd(1'b1));
    drive_cycles(1, .state(state), .valid(1'b0), .wd(wd));
  endtask

  // Run an _ACTIVE chunk (frames of 11110000 + termination; b2b_next=1 drives Valid=1 on T_end)
  virtual task run_active_chunk(
    int unsigned frames      = 4,
    bit          use_error   = 1'b0,
    logic [2:0]  wd          = 3'b011,
    bit          b2b_next    = 1'b0,
    bit          tr_in_chunk = 1'b0,
    logic [7:0]  pattern     = 8'b1111_0000
  );
    send_valid_frames(_ACTIVE, frames, wd, pattern);
    drive_cycle(.state(_ACTIVE), .valid(b2b_next), .wd(wd), .tr(tr_in_chunk),
                .vfe(use_error), .ds(!use_error));
  endtask

  // Trailing idle cycle so the final transaction is sampled on mon_cb before objection drop
  virtual task finish_drain(logic [4:0] state = _RESET);
    drive_cycle(.state(state), .valid(1'b0));
  endtask

  virtual task body();
    send_reset(reset_cycles);
    finish_drain();
  endtask
endclass

`endif // ENABLE_GENERATOR_MBRX_BASE_SEQUENCE_SVH
