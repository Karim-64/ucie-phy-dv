`ifndef DECODER_SBTX_CONTROL_PROGRESS_STOP_SEQ_SVH
`define DECODER_SBTX_CONTROL_PROGRESS_STOP_SEQ_SVH

class Decoder_SBTX_control_progress_stop_seq extends Decoder_SBTX_control_base_seq;
  `uvm_object_utils(Decoder_SBTX_control_progress_stop_seq)

  function new(string name = "Decoder_SBTX_control_progress_stop_seq");
    super.new(name);
  endfunction

  virtual task body();
    // Phase 1: ACTIVE with progress_stop == 1 while FIFO is non-empty -> IDLE must hold rd_en=0
    repeat (6) begin
      drive_control_item(.rst_n(1'b1), .state(ACTIVE), .progress_stop(1'b1), .wait_mon(1'b1));
    end

    // Phase 2: Release progress_stop == 0 so D2D packet starts processing
    repeat (2) begin
      drive_control_item(.rst_n(1'b1), .state(ACTIVE), .progress_stop(1'b0), .wait_mon(1'b1));
    end

    // Phase 3: Assert progress_stop == 1 mid-D2D transmission -> completes cleanly then stalls in IDLE
    repeat (12) begin
      drive_control_item(.rst_n(1'b1), .state(ACTIVE), .progress_stop(1'b1), .wait_mon(1'b1));
    end

    // Phase 4: Release progress_stop == 0 so Local RAR Write starts processing
    repeat (2) begin
      drive_control_item(.rst_n(1'b1), .state(ACTIVE), .progress_stop(1'b0), .wait_mon(1'b1));
    end

    // Phase 5: Assert progress_stop == 1 mid-Local RAR Write -> completes cleanly then stalls in IDLE
    repeat (10) begin
      drive_control_item(.rst_n(1'b1), .state(ACTIVE), .progress_stop(1'b1), .wait_mon(1'b1));
    end

    // Phase 6: Release progress_stop == 0 so Local RAR Read starts processing
    repeat (2) begin
      drive_control_item(.rst_n(1'b1), .state(ACTIVE), .progress_stop(1'b0), .wait_mon(1'b1));
    end

    // Phase 7: Assert progress_stop == 1 mid-Local RAR Read -> completes cleanly then stalls in IDLE
    repeat (10) begin
      drive_control_item(.rst_n(1'b1), .state(ACTIVE), .progress_stop(1'b1), .wait_mon(1'b1));
    end

    // Phase 8: Transition to PHYRETRAIN and TRAINERROR -> resumes popping into UNSUPPORTED_REQ_H
    repeat (5) begin
      drive_control_item(.rst_n(1'b1), .state(PHYRETRAIN), .progress_stop(1'b1), .wait_mon(1'b1));
    end
    repeat (5) begin
      drive_control_item(.rst_n(1'b1), .state(TRAINERROR), .progress_stop(1'b1), .wait_mon(1'b1));
    end
  endtask
endclass

`endif // DECODER_SBTX_CONTROL_PROGRESS_STOP_SEQ_SVH
