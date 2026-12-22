`ifndef DECODER_SBTX_PE_BACKPRESSURE_SEQ_SVH
`define DECODER_SBTX_PE_BACKPRESSURE_SEQ_SVH

class Decoder_SBTX_pe_backpressure_seq extends Decoder_SBTX_pe_base_seq;
  `uvm_object_utils(Decoder_SBTX_pe_backpressure_seq)

  rand int unsigned hold_cycles;
  constraint c_hold {
    hold_cycles dist {0 := 2, 1 := 3, 2 := 3, [3:6] := 4};
  }

  function new(string name = "Decoder_SBTX_pe_backpressure_seq");
    super.new(name);
  endfunction

  virtual task body();
    forever begin
      wait_for_d2d_en();

      // On every d2d_en assertion, hold d2d_resend_req=1 for hold_cycles in {0, 1, 2, [3:6]} then grant (0)
      assert (this.randomize())
        else `uvm_fatal("PE_BP_SEQ", "hold_cycles randomization failed")

      if (hold_cycles == 0) begin
        drive_pe_from_mon(1'b0);
      end
      else begin
        // Beat 0 uses already-fetched mon_item (d2d_en == 1)
        drive_pe_from_mon(1'b1);

        for (int unsigned i = 1; i < hold_cycles; i++) begin
          p_sequencer.seqr_fifo.get(mon_item);
          if (mon_item == null || mon_item.d2d_en !== 1'b1) begin
            drive_pe_from_mon(1'b0);
            break;
          end
          drive_pe_from_mon(1'b1);
        end

        if (mon_item != null && mon_item.d2d_en === 1'b1) begin
          drive_pe_item(.d2d_resend_req(1'b0), .wait_mon(1'b1));
        end
      end
    end
  endtask
endclass

`endif // DECODER_SBTX_PE_BACKPRESSURE_SEQ_SVH
