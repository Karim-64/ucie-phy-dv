import Universal_pkg::*;

module Enable_Generator_MBRX #(
  parameter NUM_LANES    = 16,
  parameter FRAME_LENGTH = 8
) (
  input  logic                            CLK,
  input  logic                            RST_n,                 // Active-low async reset (MB_RX CLK domain)
  input  LTSM_states                      LTSM_State,            // Synchronized 5-bit LTSM state
  input  logic [WIDTH_DEGRADE_LENGTH-1:0] Width_Degrade,         // 011: x16, 001: [7:0], 010: [15:8]
  input  logic                            Width_Degrade_Update,  // Synchronized width-renegotiation pulse
  input  logic                            Valid,                 // Serial Mainband Valid lane (RVLD_P)
  input  logic                            Comparison_Done,       // Data Comparator completion pulse
  input  logic                            Valid_Frame_Error,     // Valid Checker failure pulse
  input  logic                            Detec_succ,            // Valid Checker pass pulse
  input  logic                            Test_Resp,             // Sideband ready-handshake pulse
  output logic                            Vchk_EN,
  output logic                            Descr_EN,
  output logic                            Deserializer_EN1,
  output logic                            Deserializer_EN2,
  output logic                            Data_Comparator_EN,
  output logic                            Valid_Detected,
  output logic                            Comparison_Type,
  output logic                            LFSR_SEL
);

  // Width encodings (UCIe-S x16 / degraded x8)
  localparam logic [WIDTH_DEGRADE_LENGTH-1:0] WIDTH_LOWER_X8 = 3'b001;
  localparam logic [WIDTH_DEGRADE_LENGTH-1:0] WIDTH_UPPER_X8 = 3'b010;
  localparam logic [WIDTH_DEGRADE_LENGTH-1:0] WIDTH_FULL_X16 = 3'b011;

  // Sequential state registers (all 4-state logic for clean synthesis & X-propagation)
  logic                            Valid_Delay;
  logic                            Chunk_Marker;
  logic                            Test_Resp_latched;
  LTSM_states                      LTSM_State_old;
  logic [WIDTH_DEGRADE_LENGTH-1:0] Width_Degrade_reg;

  // Combinational internal & next-state signals
  logic                            state_changed;
  logic                            test_end_detected;
  logic                            eff_chunk_marker;
  logic                            eff_test_resp_latched;
  logic                            width_valid;
  logic                            enable_busy;
  logic                            chunk_marker_next;
  logic                            test_resp_latched_next;
  logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade_next;

  // ===========================================================================
  // Combinational Output & Next-State Logic
  // ===========================================================================
  always_comb begin
    // Default all outputs and next-state signals (prevents inferred latches)
    Vchk_EN                = 1'b0;
    Descr_EN               = 1'b0;
    Deserializer_EN1       = 1'b0;
    Deserializer_EN2       = 1'b0;
    Data_Comparator_EN     = 1'b0;
    Valid_Detected         = 1'b0;
    Comparison_Type        = 1'b0;
    LFSR_SEL               = 1'b0;

    state_changed          = (LTSM_State != LTSM_State_old);
    test_end_detected      = Valid_Frame_Error || Detec_succ;

    // Mask stale window / arming immediately on any LTSM state transition (Bugs #2 & #5)
    eff_chunk_marker       = state_changed ? 1'b0 : Chunk_Marker;
    eff_test_resp_latched  = state_changed ? 1'b0 : Test_Resp_latched;

    width_valid            = (Width_Degrade_reg == WIDTH_FULL_X16) ||
                             (Width_Degrade_reg == WIDTH_LOWER_X8) ||
                             (Width_Degrade_reg == WIDTH_UPPER_X8);
    enable_busy            = eff_chunk_marker && !(test_end_detected || Comparison_Done);

    chunk_marker_next      = 1'b0;
    test_resp_latched_next = 1'b0;
    width_degrade_next     = Width_Degrade_reg;

    if (RST_n) begin
      // 0-cycle positive-edge detector on Valid, masked in _RESET (#2-BUG)
      Valid_Detected = (LTSM_State != _RESET) && (~Valid_Delay) && Valid;

      case (LTSM_State)
        // ---------------------------------------------------------------------
        // Valid Training (Bring-Up): gated by Test_Resp_latched (Bugs #1 & #4)
        // ---------------------------------------------------------------------
        _MBINIT_REPAIRVAL,
        _MBTRAIN_VALVREF,
        _MBTRAIN_VALTRAINCENTER,
        _MBTRAIN_VALTRAINVREF: begin
          Vchk_EN                = eff_test_resp_latched &&
                                   (Valid_Detected || eff_chunk_marker) &&
                                   !test_end_detected;
          chunk_marker_next      = Vchk_EN;
          test_resp_latched_next = test_end_detected ? 1'b0
                                                     : (Test_Resp || eff_test_resp_latched);
        end

        // ---------------------------------------------------------------------
        // Per-Lane ID Training (Bring-Up): gated by Test_Resp_latched (Bug #1)
        // ---------------------------------------------------------------------
        _MBINIT_REVERSALMB,
        _MBINIT_REPAIRMB: begin
          Comparison_Type        = 1'b1;
          Data_Comparator_EN     = eff_test_resp_latched &&
                                   (Valid_Detected || eff_chunk_marker) &&
                                   !Comparison_Done;
          chunk_marker_next      = Data_Comparator_EN;
          test_resp_latched_next = Comparison_Done ? 1'b0
                                                   : (Test_Resp || eff_test_resp_latched);
        end

        // ---------------------------------------------------------------------
        // Data LFSR Training (Bring-Up): gated by Test_Resp_latched (Bug #1)
        // ---------------------------------------------------------------------
        _MBTRAIN_DATAVREF,
        _MBTRAIN_DATATRAINCENTER1,
        _MBTRAIN_DATATRAINVREF,
        _MBTRAIN_RXDESKEW,
        _MBTRAIN_DATATRAINCENTER2,
        _MBTRAIN_LINKSPEED: begin
          LFSR_SEL               = 1'b1;
          Data_Comparator_EN     = eff_test_resp_latched &&
                                   (Valid_Detected || eff_chunk_marker) &&
                                   !Comparison_Done;
          Descr_EN               = Data_Comparator_EN;
          chunk_marker_next      = Data_Comparator_EN;
          test_resp_latched_next = Comparison_Done ? 1'b0
                                                   : (Test_Resp || eff_test_resp_latched);
        end

        // ---------------------------------------------------------------------
        // Post Bring-Up (_ACTIVE): Cycle-0 entry (Bug #5B), zero-gap B2B
        // rollover (Bug #3), Option-2 illegal-width inhibit, unified Deser EN
        // ---------------------------------------------------------------------
        _ACTIVE: begin
          if (width_valid) begin
            chunk_marker_next = Valid_Detected || (eff_chunk_marker && !test_end_detected);
            Vchk_EN           = chunk_marker_next;
            Descr_EN          = chunk_marker_next;
            Deserializer_EN1  = chunk_marker_next &&
                                ((Width_Degrade_reg == WIDTH_LOWER_X8) ||
                                 (Width_Degrade_reg == WIDTH_FULL_X16));
            Deserializer_EN2  = chunk_marker_next &&
                                ((Width_Degrade_reg == WIDTH_UPPER_X8) ||
                                 (Width_Degrade_reg == WIDTH_FULL_X16));
          end
        end

        // ---------------------------------------------------------------------
        // _RESET and all INACTIVE states: all enables & mode selects stay 0
        // ---------------------------------------------------------------------
        default: ;
      endcase

      // Operational width register next-state (Option B alignment)
      if (LTSM_State == _RESET) begin
        width_degrade_next = WIDTH_FULL_X16;
      end else if (Width_Degrade_Update && !enable_busy) begin
        width_degrade_next = Width_Degrade;
      end
    end
  end

  // ===========================================================================
  // Sequential Registers (Active-Low Asynchronous Hardware Reset)
  // ===========================================================================
  always_ff @(posedge CLK or negedge RST_n) begin
    if (!RST_n) begin
      Valid_Delay       <= 1'b0;
      LTSM_State_old    <= _RESET;
      Chunk_Marker      <= 1'b0;
      Test_Resp_latched <= 1'b0;
      Width_Degrade_reg <= WIDTH_FULL_X16;
    end else begin
      Valid_Delay       <= Valid;
      LTSM_State_old    <= LTSM_State;
      Chunk_Marker      <= chunk_marker_next;
      Test_Resp_latched <= test_resp_latched_next;
      Width_Degrade_reg <= width_degrade_next;
    end
  end

endmodule
