`ifndef EG_RANDOM_STRESS_SEQ_SVH
`define EG_RANDOM_STRESS_SEQ_SVH

// Constrained-Random Protocol Stress  & Unconstrained Chaos Fuzzer 
class eg_random_stress_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_random_stress_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  // Configurable knobs for reuse across directed/nightly seeds
  bit          run_protocol_rand = 1'b1;
  bit          run_chaos         = 1'b1;
  int unsigned num_proto_ops     = 120;
  int unsigned num_chaos_cycles  = 5000;

  function new(string name = "eg_random_stress_seq");
    super.new(name);
  endfunction

  function logic [4:0] pick_state_from_cat(int cat);
    logic [4:0] vt[4]  = '{_MBINIT_REPAIRVAL, _MBTRAIN_VALVREF, _MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF};
    logic [4:0] pid[2] = '{_MBINIT_REVERSALMB, _MBINIT_REPAIRMB};
    logic [4:0] dl[6]  = '{_MBTRAIN_DATAVREF, _MBTRAIN_DATATRAINCENTER1, _MBTRAIN_DATATRAINVREF,
                           _MBTRAIN_RXDESKEW, _MBTRAIN_DATATRAINCENTER2, _MBTRAIN_LINKSPEED};
    logic [4:0] ina[5] = '{_SBINIT, _LINKINIT, _PHYRETRAIN, _TRAINERROR, 5'b11101};
    case (cat)
      0: return _RESET;
      1: return vt[$urandom_range(0, 3)];
      2: return pid[$urandom_range(0, 1)];
      3: return dl[$urandom_range(0, 5)];
      4: return _ACTIVE;
      default: return ina[$urandom_range(0, 4)];
    endcase
  endfunction

  // Protocol-guided constrained-random transactions
  task run_protocol_stress();
    repeat (num_proto_ops) begin
      int          cat = $urandom_range(0, 5);
      logic [4:0]  st  = pick_state_from_cat(cat);
      logic [2:0]  wd  = ($urandom_range(0, 3) == 0) ? $urandom_range(0, 7) : $urandom_range(1, 3);
      int unsigned fr  = $urandom_range(2, 6);

      // ~2% rare mid-sim async reset
      if ($urandom_range(0, 49) == 0) begin
        send_reset($urandom_range(1, 3), .randomize_inputs(1'b1));
        continue;
      end

      // Occasional idle width update (legal or illegal)
      if ($urandom_range(0, 2) == 0)
        update_width(_LINKINIT, wd);

      case (cat)
        0, 5: begin
          drive_cycles($urandom_range(1, 3), .state(st), .valid($urandom_range(0, 1)),
                       .tr($urandom_range(0, 1)), .wdu($urandom_range(0, 1)), .wd(wd));
        end
        1, 2, 3: begin
          if ($urandom_range(0, 3) != 0)
            arm_bringup(st, $urandom_range(1, 3), wd); // armed 75%, unarmed 25%
          send_valid_frames(st, fr, wd);
          if ($urandom_range(0, 4) == 0) begin
            // Mid-window state abort (no termination pulse)
            drive_cycles(1, .state(_TRAINERROR), .valid(1'b0));
          end else begin
            bit err = $urandom_range(0, 1);
            bit wdu = $urandom_range(0, 2) == 0;
            if (is_valid_train_state(st))
              drive_cycle(.state(st), .valid(1'b0), .wd(wd), .wdu(wdu), .vfe(err), .ds(!err));
            else
              drive_cycle(.state(st), .valid(1'b0), .wd(wd), .wdu(wdu), .cd(1'b1));
          end
        end
        4: begin
          bit b2b = $urandom_range(0, 1);
          run_active_chunk(.frames(fr), .use_error($urandom_range(0, 1)), .wd(wd), .b2b_next(b2b));
          if (b2b) begin
            drive_cycles(3, .state(_ACTIVE), .valid(1'b1), .wd(wd));
            drive_cycles(4, .state(_ACTIVE), .valid(1'b0), .wd(wd));
            drive_cycle(.state(_ACTIVE), .valid(1'b0), .wd(wd), .ds(1'b1));
          end
        end
      endcase
    end
  endtask

  // Unconstrained chaos fuzzer across all 32 states & 8 widths
  task run_chaos_fuzz();
    repeat (num_chaos_cycles) begin
      Enable_Generator_MBRX_sequence_item req;
      req = Enable_Generator_MBRX_sequence_item::type_id::create("req");
      start_item(req);
      if (!req.randomize() with {
        RST_n dist {1'b1 := 97, 1'b0 := 3};
      }) `uvm_fatal(get_type_name(), "Chaos randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end
  endtask

  virtual task body();
    send_reset(reset_cycles);
    if (run_protocol_rand) run_protocol_stress();
    if (run_chaos)         run_chaos_fuzz();
    finish_drain();
  endtask
endclass

`endif // EG_RANDOM_STRESS_SEQ_SVH
