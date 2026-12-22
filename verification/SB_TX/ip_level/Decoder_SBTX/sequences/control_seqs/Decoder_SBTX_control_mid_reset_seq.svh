`ifndef DECODER_SBTX_CONTROL_MID_RESET_SEQ_SVH
`define DECODER_SBTX_CONTROL_MID_RESET_SEQ_SVH

class Decoder_SBTX_control_mid_reset_seq extends Decoder_SBTX_control_base_seq;
  `uvm_object_utils(Decoder_SBTX_control_mid_reset_seq)

  function new(string name = "Decoder_SBTX_control_mid_reset_seq");
    super.new(name);
  endfunction

  virtual task run_window(int unsigned pre_cycles, int unsigned rst_cycles, bit active_st);
    if (active_st) begin
      repeat (pre_cycles) begin
        drive_control_item(.rst_n(1'b1), .state(ACTIVE), .progress_stop(1'b0), .wait_mon(1'b1));
      end
    end
    else begin
      repeat (pre_cycles) begin
        p_sequencer.seqr_fifo.get(mon_item);
        req = Decoder_SBTX_control_sequence_item::type_id::create("req");
        start_item(req);
        assert (req.randomize() with {
          rst_n         == 1'b1;
          state         != ACTIVE;
          progress_stop == 1'b0;
        }) else `uvm_fatal("CONTROL_MID_RESET_SEQ", "Randomization failed in run_window")
        p_sequencer.seqr_aport.write(req);
        finish_item(req);
      end
    end
    reset(.cycles(rst_cycles), .wait_mon(1'b1));
  endtask

  virtual task body();
    // Target 1: UNSUPPORTED_REQ_H mid-reset (1 pre + 2 rst)
    run_window(1, 2, 1'b0);

    // Target 2: UNSUPPORTED_REQ_D mid-reset (2 pre + 2 rst; release w/ empty=0)
    run_window(2, 2, 1'b0);

    // Target 3: D2D_HEADER mid-reset (1 pre + 1 rst; release w/ empty=0)
    run_window(1, 1, 1'b1);

    // Target 4: PRIORITY_ENC_WAIT mid-reset (3 pre + 2 rst; release w/ empty=0)
    run_window(3, 2, 1'b1);

    // Target 5: D2D_DATA mid-reset (2 pre + 3 rst)
    run_window(2, 3, 1'b1);

    // Target 6: RESP_HEADER mid-reset (3 pre + 2 rst)
    run_window(3, 2, 1'b1);

    // Target 7: RESP_DATA mid-reset (6 pre + 2 rst)
    run_window(6, 2, 1'b1);

    // Post-reset recovery: empty_flag == 1 on release (3 cyc) + 2 recovery packets (15 cyc)
    repeat (18) begin
      drive_control_item(.rst_n(1'b1), .state(ACTIVE), .progress_stop(1'b0), .wait_mon(1'b1));
    end
  endtask
endclass

`endif // DECODER_SBTX_CONTROL_MID_RESET_SEQ_SVH
