`ifndef LFSR_RANDOM_SOAK_SEQ_SVH
`define LFSR_RANDOM_SOAK_SEQ_SVH

// ---------------------------------------------------------------------------
//  Test 6 Sequence: Weighted Constrained-Random Soak Stress (TC-26)
//  Mixes ACTIVE gapped bursts, all 6 MBTRAIN 4K bursts, non-LFSR/reserved
//  bypasses, mid-burst async resets, and controlled corner injections.
// ---------------------------------------------------------------------------
class lfsr_random_soak_seq extends All_Lanes_LFSR_MBRX_base_sequence;
  `uvm_object_utils(lfsr_random_soak_seq)

  rand int unsigned num_phases;
  rand bit          allow_bug_injections; // 1 = include zero-gap / post-rst / EN=0,SEL_3=1 corners

  constraint c_defaults {
    soft num_phases           == 150;
    soft allow_bug_injections == 1'b1;
  }

  static const int unsigned BURST_LENS [0:4] = '{16, 32, 64, 128, 512};

  function new(string name = "lfsr_random_soak_seq");
    super.new(name);
  endfunction

  task body();
    LTSM_states cur_op = _RESET;

    do_reset(3, 1, _RESET);

    for (int unsigned phase_idx = 0; phase_idx < num_phases; phase_idx++) begin
      int unsigned kind = $urandom_range(0, 99);

      if (kind < 35) begin
        // Weighted ACTIVE phase: 1..4 chunks separated by 1..20 cycle idle gaps
        int unsigned num_chunks = $urandom_range(1, 4);
        if (cur_op != _ACTIVE) begin
          drive_rand_item(1'b1, _ACTIVE, 1'b0, 1'b0);
          cur_op = _ACTIVE;
        end
        for (int unsigned c = 0; c < num_chunks; c++) begin
          do_burst(_ACTIVE, 1'b1, 1'b0, BURST_LENS[$urandom_range(0, 4)]);
          do_burst(_ACTIVE, 1'b0, 1'b0, $urandom_range(1, 20));
        end
      end else if (kind < 65) begin
        // Weighted MBTRAIN 4K-UI pattern phase across all 6 LFSR states
        int unsigned mb_idx = $urandom_range(0, 5);
        LTSM_states next_mb = MBTRAIN_LFSR_STATES[mb_idx];
        if (!allow_bug_injections && next_mb == cur_op)
          next_mb = MBTRAIN_LFSR_STATES[(mb_idx + 1) % 6];
        do_burst(next_mb, 1'b1, 1'b1, 4096, 1);
        cur_op = next_mb;
      end else if (kind < 82) begin
        // Non-LFSR / LINKINIT / PHYRETRAIN / TRAINERROR / reserved idle bypass
        int unsigned idle_sel = $urandom_range(0, 3);
        if (idle_sel < 3) begin
          LTSM_states idle_op;
          case (idle_sel)
            0: idle_op = NON_LFSR_STATES[$urandom_range(0, 5)];
            1: idle_op = _LINKINIT;
            default: idle_op = ($urandom_range(0, 1)) ? _PHYRETRAIN : _TRAINERROR;
          endcase
          do_burst(idle_op, 1'b0, 1'b0, 8);
          cur_op = idle_op;
        end else begin
          int unsigned rsvd_val = $urandom_range(25, 31);
          LTSM_states  rsvd_op  = LTSM_states'(rsvd_val[4:0]);
          for (int unsigned c = 0; c < 8; c++)
            drive_item(1'b1, rsvd_op, 1'b0, 1'b0, $urandom());
          cur_op = rsvd_op;
        end
      end else if (kind < 92) begin
        // Occasional mid-operation async reset recovery
        do_reset($urandom_range(1, 5), 1, _RESET);
        cur_op = _RESET;
      end else begin
        // Controlled corner / edge-case injection
        if (allow_bug_injections) begin
          case ($urandom_range(0, 2))
            0: begin
              do_burst(_MBTRAIN_DATAVREF, 1'b0, 1'b1, 4);
              cur_op = _MBTRAIN_DATAVREF;
            end
            1: begin
              do_burst(_MBTRAIN_LINKSPEED, 1'b1, 1'b1, 4, 1);
              do_burst(_ACTIVE,            1'b1, 1'b0, 16, 0);
              cur_op = _ACTIVE;
            end
            default: begin
              do_reset(2, 0, _MBTRAIN_DATAVREF);
              do_burst(_MBTRAIN_DATAVREF, 1'b1, 1'b1, 16, 0);
              cur_op = _MBTRAIN_DATAVREF;
            end
          endcase
        end else begin
          if (cur_op != _ACTIVE) begin
            drive_rand_item(1'b1, _ACTIVE, 1'b0, 1'b0);
            cur_op = _ACTIVE;
          end
          drive_rand_item(1'b1, _ACTIVE, 1'b1, 1'b0);
          drive_rand_item(1'b1, _ACTIVE, 1'b1, 1'b1);
          drive_rand_item(1'b1, _ACTIVE, 1'b1, 1'b0);
        end
      end
    end
  endtask
endclass

`endif // LFSR_RANDOM_SOAK_SEQ_SVH
