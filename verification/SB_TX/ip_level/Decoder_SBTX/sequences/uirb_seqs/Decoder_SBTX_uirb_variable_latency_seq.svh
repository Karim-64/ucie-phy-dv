`ifndef DECODER_SBTX_UIRB_VARIABLE_LATENCY_SEQ_SVH
`define DECODER_SBTX_UIRB_VARIABLE_LATENCY_SEQ_SVH

class Decoder_SBTX_uirb_variable_latency_seq extends Decoder_SBTX_uirb_base_seq;
  `uvm_object_utils(Decoder_SBTX_uirb_variable_latency_seq)

  int unsigned delay_sweep[5] = '{1, 2, 3, 4, 5};
  int unsigned sweep_idx = 0;

  function new(string name = "Decoder_SBTX_uirb_variable_latency_seq");
    super.new(name);
  endfunction

  virtual task body();
    sweep_idx = 0;
    forever begin
      int unsigned cur_delay;
      if (!Decoder_SBTX_uirb_sequence_item::req_pending) begin
        wait_for_uirb_en();
      end
      else begin
        p_sequencer.seqr_fifo.get(mon_item);
      end

      req = Decoder_SBTX_uirb_sequence_item::type_id::create("req");
      start_item(req);
      req.uirb_be    = (mon_item != null) ? mon_item.uirb_be    : '0;
      req.uirb_wr_en = (mon_item != null) ? mon_item.uirb_wr_en : '0;
      req.uirb_rd_en = (mon_item != null) ? mon_item.uirb_rd_en : '0;
      req.uirb_addr  = (mon_item != null) ? mon_item.uirb_addr  : '0;
      req.uirb_data  = (mon_item != null) ? mon_item.uirb_data  : '0;

      cur_delay = delay_sweep[sweep_idx % 5];

      // Drive non-zero data when uirb_done == 0 to verify DUT ignores UIRB_Resp while !UIRB_Done
      assert (req.randomize() with {
        done_delay == local::cur_delay;
        if (!uirb_done) {
          uirb_resp != 64'h0;
        }
      }) else `uvm_fatal("UIRB_VAR_LAT_SEQ", "Randomization failed")

      if (req.uirb_done === 1'b1) begin
        sweep_idx++;
      end

      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
  endtask
endclass

`endif // DECODER_SBTX_UIRB_VARIABLE_LATENCY_SEQ_SVH
