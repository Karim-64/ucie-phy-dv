`ifndef DECODER_SBTX_CONTROL_NON_ACTIVE_SEQ_SVH
`define DECODER_SBTX_CONTROL_NON_ACTIVE_SEQ_SVH

class Decoder_SBTX_control_non_active_seq extends Decoder_SBTX_control_base_seq;
  `uvm_object_utils(Decoder_SBTX_control_non_active_seq)

  int unsigned hold_cycles     = 2;
  bit          run_forever     = 1'b1;
  bit          use_fixed_state = 1'b0;
  LTSM_state_e fixed_state     = RESET;
  bit          randomize_pstop = 1'b1;
  logic        fixed_pstop     = 1'b0;

  function new(string name = "Decoder_SBTX_control_non_active_seq");
    super.new(name);
  endfunction

  virtual task drive_one_cycle();
    if (use_fixed_state && !randomize_pstop) begin
      drive_control_item(.rst_n(1'b1), .state(fixed_state), .progress_stop(fixed_pstop), .wait_mon(1'b1));
    end
    else begin
      if ($time > 0) p_sequencer.seqr_fifo.get(mon_item);
      req = Decoder_SBTX_control_sequence_item::type_id::create("req");
      start_item(req);
      if (use_fixed_state) begin
        assert (req.randomize() with {
          rst_n == 1'b1;
          state == local::fixed_state;
          if (local::randomize_pstop) {
            progress_stop dist {1'b0 := 50, 1'b1 := 50};
          } else {
            progress_stop == local::fixed_pstop;
          }
        }) else `uvm_fatal("CONTROL_NON_ACTIVE_SEQ", "Randomization failed in drive_one_cycle")
      end
      else begin
        assert (req.randomize() with {
          rst_n == 1'b1;
          state != ACTIVE;
          if (local::randomize_pstop) {
            progress_stop dist {1'b0 := 50, 1'b1 := 50};
          } else {
            progress_stop == local::fixed_pstop;
          }
        }) else `uvm_fatal("CONTROL_NON_ACTIVE_SEQ", "Randomization failed in drive_one_cycle")
      end
      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
  endtask

  virtual task body();
    if (run_forever) begin
      forever begin
        drive_one_cycle();
      end
    end
    else begin
      repeat (hold_cycles) begin
        drive_one_cycle();
      end
    end
  endtask
endclass

`endif // DECODER_SBTX_CONTROL_NON_ACTIVE_SEQ_SVH
