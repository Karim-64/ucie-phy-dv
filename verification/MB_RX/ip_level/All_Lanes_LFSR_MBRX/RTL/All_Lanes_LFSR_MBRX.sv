import Universal_pkg ::* ; 

module All_Lanes_LFSR_MBRX #(
  parameter int LFSR_WIDTH = 23,
  parameter int NUM_LANES  = 16
) (
  input  logic                 MB_CLK,        // Clock signal
  input  logic                 RST_n,         // Asynchronous active-low reset
  input  LTSM_states           Opcode_Synch,  // LTSM state opcode for reseed on transition
  input  logic                 EN,            // Enable signal
  input  logic [NUM_LANES-1:0] Data_In,       // Input bits of all LFSR lanes
  input  logic                 SEL_3,         // 0 = ACTIVE descrambling, 1 = MBTRAIN pattern gen
  output logic [NUM_LANES-1:0] Data_Out       // Output bits of all LFSR lanes
);

  // Galois polynomial G(X) = X^23 + X^21 + X^16 + X^8 + X^5 + X^2 + 1
  localparam logic [LFSR_WIDTH-1:0] TAP_MASK = 23'h210125;

  // UCIe Table 4-4 modulo-8 lane seeds (Lanes 0..7 and 8..15)
  localparam logic [LFSR_WIDTH-1:0] LFSR_SEEDS [0:7] = '{
    23'h1DBFBC, // Lane 0 / 8
    23'h0607BB, // Lane 1 / 9
    23'h1EC760, // Lane 2 / 10
    23'h18C0DB, // Lane 3 / 11
    23'h010F12, // Lane 4 / 12
    23'h19CFC9, // Lane 5 / 13
    23'h0277CE, // Lane 6 / 14
    23'h1BB807  // Lane 7 / 15
  };

  // Shared control registers (19 FFs total) + NUM_LANES x 23-bit lane LFSRs
  logic [4:0]                           prev_opcode;
  logic                                 post_rst_sync;
  logic [11:0]                          mbtrain_ui_cnt;
  logic                                 in_mbtrain_test;
  logic [NUM_LANES-1:0][LFSR_WIDTH-1:0] lfsr_reg;

  // Combinational control & datapath intermediates
  logic                 opcode_changed;
  logic [11:0]          ui_cnt_eff;
  logic                 in_mbtrain_eff;
  logic                 reseed_on_edge;
  logic [NUM_LANES-1:0] lfsr_msb;
  logic [NUM_LANES-1:0] mux_data;

  function automatic logic [LFSR_WIDTH-1:0] galois_next(input logic [LFSR_WIDTH-1:0] s);
    galois_next = {s[LFSR_WIDTH-2:0], 1'b0} ^ (s[LFSR_WIDTH-1] ? TAP_MASK : '0);
  endfunction

  // -------------------------------------------------------------------------
  //  Combinational Pre-Edge Control & 0-Cycle Output Path
  // -------------------------------------------------------------------------
  always_comb begin
    opcode_changed = post_rst_sync && (5'(Opcode_Synch) != prev_opcode);
    ui_cnt_eff     = opcode_changed ? 12'd0 : mbtrain_ui_cnt;
    in_mbtrain_eff = opcode_changed ? 1'b0  : in_mbtrain_test;

    // Reseed on: 4096-UI rollover | MBTRAIN EN=0 end/abort | legal EN=0 opcode change
    reseed_on_edge = (EN && SEL_3 && (ui_cnt_eff == 12'd4095))
                  || (!EN && (in_mbtrain_eff || SEL_3))
                  || (!EN && opcode_changed);

    for (int i = 0; i < NUM_LANES; i++) begin
      lfsr_msb[i] = opcode_changed ? LFSR_SEEDS[i % 8][LFSR_WIDTH-1] : lfsr_reg[i][LFSR_WIDTH-1];
      mux_data[i] = SEL_3 ? 1'b0 : Data_In[i];
      Data_Out[i] = EN ? (mux_data[i] ^ lfsr_msb[i]) : Data_In[i];
    end
  end

  // -------------------------------------------------------------------------
  //  Sequential State Update (Pure Async RST_n Only — DFT Clean)
  // -------------------------------------------------------------------------
  always_ff @(posedge MB_CLK or negedge RST_n) begin
    if (!RST_n) begin
      prev_opcode     <= 5'd0;
      post_rst_sync   <= 1'b0;
      mbtrain_ui_cnt  <= 12'd0;
      in_mbtrain_test <= 1'b0;
      for (int i = 0; i < NUM_LANES; i++) begin
        lfsr_reg[i] <= LFSR_SEEDS[i % 8];
      end
    end else begin
      prev_opcode   <= 5'(Opcode_Synch);
      post_rst_sync <= 1'b1;

      if (EN) begin
        if (SEL_3) begin
          in_mbtrain_test <= 1'b1;
          mbtrain_ui_cnt  <= (ui_cnt_eff == 12'd4095) ? 12'd0 : (ui_cnt_eff + 12'd1);
        end else begin
          in_mbtrain_test <= 1'b0;
          mbtrain_ui_cnt  <= 12'd0;
        end
      end else if (in_mbtrain_eff || SEL_3 || opcode_changed) begin
        in_mbtrain_test <= 1'b0;
        mbtrain_ui_cnt  <= 12'd0;
      end

      for (int i = 0; i < NUM_LANES; i++) begin
        if (reseed_on_edge) begin
          lfsr_reg[i] <= LFSR_SEEDS[i % 8];
        end else if (EN) begin
          lfsr_reg[i] <= opcode_changed ? galois_next(LFSR_SEEDS[i % 8]) : galois_next(lfsr_reg[i]);
        end
      end
    end
  end

endmodule
