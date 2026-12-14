module PerLaneID_Generator_assertions (
    input logic MB_CLK,
    input logic PerLaneID_EN,
    input logic [1:0] width_degrade_LTSM_Synch,
    input logic [1:0] registered_width,
    input wire logic [7:0] Lanes [15:0],
    input logic [7:0] Valid,
    input logic VLD_SER_EN,
    input logic LANE_SER_EN,
    input logic Done_3
);
  localparam int TRAINING_CYCLES = 128 * 16;
  int unsigned enabled_cycles = 0;
  wire sending = PerLaneID_EN && enabled_cycles < TRAINING_CYCLES &&
                 registered_width != 2'b00;

  always @(posedge MB_CLK) begin
    if (PerLaneID_EN) begin
      if (enabled_cycles < TRAINING_CYCLES)
        enabled_cycles <= enabled_cycles + 1;
    end else
      enabled_cycles <= 0;
  end

  capture_width_when_disabled: assert property (@(posedge MB_CLK)
    !PerLaneID_EN |=> registered_width === $past(width_degrade_LTSM_Synch));

  hold_width_when_enabled: assert property (@(posedge MB_CLK)
    PerLaneID_EN |=> $stable(registered_width));

  framing_and_serializer_enables: assert property (@(posedge MB_CLK)
    !$isunknown(sending) |=> (Valid == ($past(sending) ? 8'h0f : 8'h00)) &&
                            (VLD_SER_EN == $past(sending)) &&
                            (LANE_SER_EN == $past(sending)));

  done_on_final_cycle_only: assert property (@(posedge MB_CLK)
    !$isunknown(PerLaneID_EN) |=>
      Done_3 == $past(PerLaneID_EN && enabled_cycles == TRAINING_CYCLES - 1));

  for (genvar lane = 0; lane < 16; lane++) begin : check_lane
    localparam logic [7:0] LANE_ID = lane;
    localparam logic [15:0] LANE_PATTERN = {4'ha, LANE_ID, 4'ha};
    wire lane_enabled = sending &&
        (registered_width == 2'b11 || (lane < 8 && registered_width == 2'b01) ||
                                      (lane >= 8 && registered_width == 2'b10));
    wire [7:0] expected_byte = lane_enabled
        ? (enabled_cycles[3] ? LANE_PATTERN[15:8] : LANE_PATTERN[7:0]) : 8'h00;

    check_pattern_and_inactive_lane: assert property (@(posedge MB_CLK)
      !$isunknown(expected_byte) |=> Lanes[lane] == $past(expected_byte));
  end

  covered_width_change: cover property (@(posedge MB_CLK)
    PerLaneID_EN && enabled_cycles inside {[1:2047]} &&
    registered_width == 2'b11 && width_degrade_LTSM_Synch == 2'b01 &&
    $changed(width_degrade_LTSM_Synch) ##1 registered_width == 2'b11);

  covered_completion: cover property (@(posedge MB_CLK) $rose(Done_3));
endmodule
