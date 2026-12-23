`ifndef DECODER_SBTX_UIRB_SEQUENCE_ITEM_SVH
`define DECODER_SBTX_UIRB_SEQUENCE_ITEM_SVH

class Decoder_SBTX_uirb_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(Decoder_SBTX_uirb_sequence_item)

  // Stimulus fields (driven to the uirb interface)
  rand logic            uirb_done;
  rand logic [2*NC-1:0] uirb_resp;
  rand int unsigned     done_delay; // 0 = no effect (default); [1:5] = exact LCLK cycles when constrained inline

  // Response fields (sampled from the uirb interface)
  logic [7:0]      uirb_be    = '0;
  logic            uirb_wr_en = 0;
  logic            uirb_rd_en = 0;
  logic [23:0]     uirb_addr  = '0;
  logic [2*NC-1:0] uirb_data  = '0;

  // Handshake latency tracking (thesis bound: uirb_done <= 5 LCLK cycles)
  static bit              req_pending   = 1'b0;
  static bit              pending_is_rd = 1'b0;
  static bit              pending_is_wr = 1'b0;
  static logic [23:0]     pending_addr  = '0;
  static logic [7:0]      pending_be    = '0;
  static logic [2*NC-1:0] pending_data  = '0;
  static int unsigned     wait_cycles   = 0;
  static int unsigned     target_delay  = 0;

  // Register space model (20 addresses spread across 24-bit range)
  static const logic [23:0] VALID_ADDRS [20] = '{
    24'h03_A713, 24'h0E_4C98, 24'h17_93E1, 24'h22_D50C, 24'h2F_18A7,
    24'h3B_6F28, 24'h45_C27D, 24'h51_0B40, 24'h5E_8E65, 24'h69_31B8,
    24'h74_FA12, 24'h82_54CF, 24'h8D_B938, 24'h98_2E76, 24'hA6_70F0,
    24'hB3_DC5B, 24'hC1_4894, 24'hCF_92A9, 24'hE4_15DE, 24'hF7_E360
  };
  static logic [2*NC-1:0] reg_mem [logic [23:0]];
  logic [2*NC-1:0]        rd_data_val = '0;

  function new(string name = "Decoder_SBTX_uirb_sequence_item");
    super.new(name);
    if (reg_mem.num() == 0) init_reg_mem();
  endfunction

  static function void init_reg_mem();
    foreach (VALID_ADDRS[i]) begin
      case (i % 4)
        0: reg_mem[VALID_ADDRS[i]] = 64'h0000_0000_0000_0000;
        1: reg_mem[VALID_ADDRS[i]] = 64'hFFFF_FFFF_FFFF_FFFE;
        2: reg_mem[VALID_ADDRS[i]] = 64'hAAAA_AAAA_AAAA_AAAA;
        3: reg_mem[VALID_ADDRS[i]] = 64'h5555_5555_5555_5554;
      endcase
    end
  endfunction

  // Called from seq/vseq whenever control asserts rst_n == 0
  static function void reset_history();
    req_pending   = 1'b0;
    pending_is_rd = 1'b0;
    pending_is_wr = 1'b0;
    pending_addr  = '0;
    pending_be    = '0;
    pending_data  = '0;
    wait_cycles   = 0;
    target_delay  = 0;
    init_reg_mem();
  endfunction

  // -------------------------------------------------------------------------
  // Constraints
  // -------------------------------------------------------------------------
  constraint c_done_delay {
    soft done_delay == 0; // Unconstrained inline -> 0 (no effect on default timing)
    done_delay <= 5;      // Thesis bound: max 5 LCLK cycles
  }

  constraint c_uirb_done_timing {
    // No active or pending request -> keep uirb_done deasserted
    if (!(req_pending || uirb_wr_en || uirb_rd_en)) {
      soft uirb_done == 1'b0;
    }
    // done_delay constrained inline (latched in target_delay once request starts) -> hard timing enforcement
    else if (((target_delay != 0) ? target_delay : done_delay) != 0) {
      if (wait_cycles >= (((target_delay != 0) ? target_delay : done_delay) - 1)) {
        uirb_done == 1'b1;
      }
      else {
        uirb_done == 1'b0;
      }
    }
    // Default when done_delay is NOT constrained inline: 50/50 per cycle, forced done at 5th cycle
    else if (wait_cycles >= 4) {
      soft uirb_done == 1'b1;
    }
    else {
      soft uirb_done dist {1'b1 := 1, 1'b0 := 1};
    }
  }

  constraint c_uirb_resp_valid {
    // UIRB_Resp carries 64-bit read data concurrently with UIRB_Done;
    // drive 0 when idle or completing a write; return register data on reads
    if (!uirb_done || !(pending_is_rd || uirb_rd_en)) {
      soft uirb_resp == '0;
    }
    else {
      uirb_resp == rd_data_val;
    }
  }

  function void pre_randomize();
    logic [23:0] raddr;
    if (reg_mem.num() == 0) init_reg_mem();
    raddr = req_pending ? pending_addr : uirb_addr;
    rd_data_val = reg_mem.exists(raddr) ? reg_mem[raddr] : '0;
  endfunction

  function void post_randomize();
    if (uirb_done === 1'b1) begin
      if (pending_is_wr || (uirb_wr_en === 1'b1)) begin
        logic [23:0]     waddr = req_pending ? pending_addr : uirb_addr;
        logic [7:0]      wbe   = req_pending ? pending_be   : uirb_be;
        logic [2*NC-1:0] wdata = req_pending ? pending_data : uirb_data;
        if (!reg_mem.exists(waddr)) reg_mem[waddr] = '0;
        for (int b = 0; b < 8; b++) begin
          if (wbe[b]) reg_mem[waddr][b*8 +: 8] = wdata[b*8 +: 8];
        end
      end
      req_pending   = 1'b0;
      pending_is_rd = 1'b0;
      pending_is_wr = 1'b0;
      pending_addr  = '0;
      pending_be    = '0;
      pending_data  = '0;
      wait_cycles   = 0;
      target_delay  = 0;
    end
    else if (req_pending) begin
      wait_cycles = wait_cycles + 1;
    end
    else if ((uirb_wr_en === 1'b1) || (uirb_rd_en === 1'b1)) begin
      req_pending   = 1'b1;
      pending_is_rd = (uirb_rd_en === 1'b1);
      pending_is_wr = (uirb_wr_en === 1'b1);
      pending_addr  = uirb_addr;
      pending_be    = uirb_be;
      pending_data  = uirb_data;
      wait_cycles   = 1;
      if (done_delay != 0)
        target_delay = done_delay;
    end
    else begin
      req_pending   = 1'b0;
      pending_is_rd = 1'b0;
      pending_is_wr = 1'b0;
      wait_cycles   = 0;
      if (done_delay != 0)
        target_delay = done_delay;
    end
  endfunction

  virtual function string convert2string();
    return $sformatf(
      "Decoder_SBTX_uirb_seq_item: uirb_be=0x%0h uirb_wr_en=%0b uirb_rd_en=%0b uirb_addr=0x%0h uirb_done=%0b done_delay=%0d uirb_resp=0x%0h uirb_data=0x%0h",
      uirb_be, uirb_wr_en, uirb_rd_en, uirb_addr, uirb_done, done_delay, uirb_resp, uirb_data
    );
  endfunction
endclass

`endif // DECODER_SBTX_UIRB_SEQUENCE_ITEM_SVH