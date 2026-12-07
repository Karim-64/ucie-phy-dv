`ifndef SBTX_FIFO_2PHASE_EMPTY_BUBBLE_SEQ_SVH
`define SBTX_FIFO_2PHASE_EMPTY_BUBBLE_SEQ_SVH

// T12: 2-phase messages with short (1..8c) and long (>8c) inter-phase FIFO empty bubbles (Trap #6)
class sbtx_fifo_2phase_empty_bubble_seq extends fsm_sbtx_base_sequence;
  `uvm_object_utils(sbtx_fifo_2phase_empty_bubble_seq)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  function new(string name = "sbtx_fifo_2phase_empty_bubble_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned short_bub, long_bub;
    logic [2:0]  post_op;
    `uvm_info(get_type_name(), "Starting T12: sbtx_fifo_2phase_empty_bubble_seq", UVM_LOW)

    send_reset(.n(4));
    drive_cycles(.n(2), .rst_n(1'b1), .opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));
    run_happy_bringup(.detect_delay_cycles(15), .out_reset_frames(1));

    // 1. Short bubble (1..8 cycles) in SBINIT_done context
    short_bub = $urandom_range(2, 7);
    push_2phase_msg(.opcode(OPCODE_SBINIT), .bubble_cycles(short_bub), .send_pattern(1'b0), .patt_recev(1'b0));
    wait_for_fifo_drain(.opcode(OPCODE_SBINIT), .send_pattern(1'b0), .patt_recev(1'b0));

    // 2. Post-SBINIT short bubbles & long bubbles (>8 cycles)
    post_op = pick_post_sbinit_opcode();
    drive_cycles(.n(3), .rst_n(1'b1), .opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));

    repeat (2) begin
      short_bub = $urandom_range(1, 8);
      push_2phase_msg(.opcode(post_op), .bubble_cycles(short_bub), .send_pattern(1'b0), .patt_recev(1'b0));
      wait_for_fifo_drain(.opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
    end

    repeat (2) begin
      long_bub = $urandom_range(10, 25);
      push_2phase_msg(.opcode(post_op), .bubble_cycles(long_bub), .send_pattern(1'b0), .patt_recev(1'b0));
      wait_for_fifo_drain(.opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
    end

    drive_cycles(.n(5), .rst_n(1'b1), .opcode(post_op), .send_pattern(1'b0), .patt_recev(1'b0));
  endtask
endclass

`endif // SBTX_FIFO_2PHASE_EMPTY_BUBBLE_SEQ_SVH
