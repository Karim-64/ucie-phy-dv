`ifndef DECODER_SBTX_PE_HOLD_SEQ_SVH
`define DECODER_SBTX_PE_HOLD_SEQ_SVH

class Decoder_SBTX_pe_hold_seq extends Decoder_SBTX_pe_base_seq;
  `uvm_object_utils(Decoder_SBTX_pe_hold_seq)

  function new(string name = "Decoder_SBTX_pe_hold_seq");
    super.new(name);
  endfunction

  virtual task body();
    int unsigned hold_cnt = 0;
    forever begin
      wait_for_d2d_en();
      // Assert d2d_resend_req == 1 only while d2d_en == 1 (up to 3 cycles), then 1 cycle 0
      drive_pe_from_mon(1'b1);
      repeat (2) begin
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
      hold_cnt++;
    end
  endtask
endclass

`endif // DECODER_SBTX_PE_HOLD_SEQ_SVH
