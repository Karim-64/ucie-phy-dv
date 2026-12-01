`ifndef SBTX_FULL_CONSTRAINED_RANDOM_STRESS_SEQ_SVH
`define SBTX_FULL_CONSTRAINED_RANDOM_STRESS_SEQ_SVH

// T17: Multi-seed full-protocol constrained-random soak & coverage closure sequence
class sbtx_full_constrained_random_stress_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_full_constrained_random_stress_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  int unsigned num_sessions = 8;

  function new(string name = "sbtx_full_constrained_random_stress_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned mode;
    int unsigned delay_c;
    int unsigned n_msgs;
    int unsigned bubble_c;
    logic [2:0]  op;
    logic        sp_noise;

    `uvm_info(get_type_name(), "Starting T17: sbtx_full_constrained_random_stress_seq", UVM_LOW)

    send_reset(.n(4));

    for (int unsigned s = 0; s < num_sessions; s++) begin
      mode = $urandom_range(0, 4);

      case (mode)
        // Mode 0: RESET -> SBINIT bring-up with random Patt_Recev delay + SBINIT_done + post-SBINIT traffic
        0: begin
          drive_cycles(.n($urandom_range(2, 5)), .rst_n(1'b1), .opcode(OPCODE_RESET), .send_pattern($urandom_range(0, 1)), .patt_recev(1'b0));
          drive_cycles(.n($urandom_range(2, 6)), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
          delay_c = $urandom_range(5, 1200);
          drive_cycles(.n(delay_c), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
          drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
          wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));

          repeat ($urandom_range(1, 2))
            wait_for_alarm_32(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(200));

          // SBINIT_done FIFO traffic
          push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
          wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

          // Post-SBINIT mixed 1-phase & 2-phase traffic with random bubbles & Send_Pattern noise
          op = pick_post_sbinit_opcode();
          n_msgs = $urandom_range(2, 5);
          repeat (n_msgs) begin
            sp_noise = $urandom_range(0, 1);
            if ($urandom_range(0, 1)) begin
              push_1phase_msg(.opcode(op), .send_pattern(sp_noise), .patt_recev(1'b0));
            end else begin
              bubble_c = ($urandom_range(0, 2) == 0) ? 0 : $urandom_range(1, 15);
              push_2phase_msg(.opcode(op), .bubble_cycles(bubble_c), .send_pattern(sp_noise), .patt_recev(1'b0));
            end
          end
          wait_for_fifo_drain(.opcode(op), .send_pattern(1'b0), .patt_recev(1'b0));
        end

        // Mode 1: Shortcut IDLE -> Pattern_Detected + Out_Reset_Mess mid-frame Send_Pattern drop
        1: begin
          send_reset(.n(3));
          drive_cycles(.n($urandom_range(2, 8)), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b1));
          wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1), .max_cycles(800));
          push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
          drive_cycles(.n($urandom_range(10, 70)), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
          wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
        end

        // Mode 2: Soft re-entry (post-SBINIT -> RESET -> SBINIT without RST_n)
        2: begin
          op = pick_post_sbinit_opcode();
          drive_cycles(.n(3), .rst_n(1'b1), .opcode(op), .send_pattern(1'b0), .patt_recev(1'b0));
          push_1phase_msg(.opcode(op), .send_pattern(1'b0), .patt_recev(1'b0));
          wait_for_fifo_drain(.opcode(op), .send_pattern(1'b0), .patt_recev(1'b0));

          drive_cycles(.n(3), .rst_n(1'b1), .opcode(OPCODE_RESET), .send_pattern(1'b1), .patt_recev(1'b0));
          drive_cycles(.n(3), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
          push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0)); // locked out
          drive_cycles(.n(6), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
          drive_cycles(.n($urandom_range(10, 80)), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
          drive_cycle(.rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b1));
          wait_for_patt_cycle_done(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1000));
          wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
        end

        // Mode 3: Random async reset injection mid-operation
        3: begin
          drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
          drive_cycles(.n($urandom_range(15, 250)), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0));
          send_reset(.n($urandom_range(2, 5)), .opcode(OPCODE_RESET), .send_pattern($urandom_range(0, 1)), .patt_recev(1'b0));
        end

        // Mode 4: Full 8 ms timeout abort + lockout check
        default: begin
          send_reset(.n(3));
          drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
          repeat (TIMER_CYCLES) begin
            wait_for_alarm_1ms(.opcode(OPCODE_SBINIT), .send_pattern(1'b1), .patt_recev(1'b0), .max_cycles(1500));
          end
          push_1phase_msg(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
          drive_cycles(.n(10), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
          wait_for_fifo_drain(.opcode(OPCODE_TRAINERROR), .send_pattern(1'b0), .patt_recev(1'b0));
        end
      endcase
    end

    drive_cycles(.n(6), .rst_n(1'b1), .opcode(OPCODE_ACTIVE), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_FULL_CONSTRAINED_RANDOM_STRESS_SEQ_SVH
