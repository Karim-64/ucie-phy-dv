// `timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import valid_checker_mbrx_pkg::*;
  import Universal_pkg::*;

  bit CLK;

  // Clock generator
  initial begin
    CLK = 0;
    forever begin
      #1 CLK = ~CLK;
    end
  end

  // Interface instantiations (one per agent)
  valid_checker_mbrx_vc_if #(.FRAME_LENGTH(FRAME_LENGTH)) vc_if (.CLK(CLK));

  // DUT instantiation
  Valid_Checker_MBRX #(
    .FRAME_LENGTH(FRAME_LENGTH)
  ) dut (
    .CLK(CLK),
    .RST_n(vc_if.rst_n),
    .LTSM_State(LTSM_states'(vc_if.ltsm_state)),
    .Sampled_Bit(vc_if.sampled_bit),
    .Valid_EN(vc_if.valid_en),
    .Width_Degrade_Update(vc_if.width_degrade_update),
    .Width_Degrade(vc_if.width_degrade),
    .Error_Threshold(vc_if.error_threshold),
    .Seq_Done(vc_if.seq_done),
    .Detec_succ(vc_if.detec_succ),
    .Valid_Frame_Error(vc_if.valid_frame_error),
    .Chunk_Error_Free(vc_if.chunk_error_free),
    .Chunk_Errored(vc_if.chunk_errored)
  );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual valid_checker_mbrx_vc_if#(FRAME_LENGTH))::set(
        null, "uvm_test_top", "VALID_CHECKER_MBRX_VC_VIF", vc_if);
    run_test();
  end
endmodule
