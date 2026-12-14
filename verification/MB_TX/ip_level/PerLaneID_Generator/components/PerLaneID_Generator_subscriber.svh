`ifndef PERLANEID_GENERATOR_SUBSCRIBER_SVH
`define PERLANEID_GENERATOR_SUBSCRIBER_SVH

class PerLaneID_Generator_subscriber extends uvm_subscriber #(PerLaneID_Generator_sequence_item);
  `uvm_component_utils(PerLaneID_Generator_subscriber)

  localparam int TRAINING_CYCLES = 128 * 16;
  logic [1:0] registered_width;
  int unsigned enabled_cycles;
  bit restart_pending;

  covergroup PerLaneID_Generator_cg with function sample(
      logic [1:0] width, bit start, bit pattern_ok, bit upper_byte,
      bit complete, bit idle_clear, bit abort_run, bit restart_run, bit width_held
  );
    option.per_instance = 1;

    cp_start_width: coverpoint width iff (start) {
      bins disabled_width = {2'b00};
      bins lower_x8 = {2'b01};
      bins upper_x8 = {2'b10};
      bins full_x16 = {2'b11};
    }

    // A hit requires the expected byte on every lane and the correct framing.
    cp_lane_pattern: coverpoint {width, upper_byte} iff (pattern_ok) {
      bins zero_width = {3'b000, 3'b001};
      bins lower_x8_low = {3'b010};
      bins lower_x8_high = {3'b011};
      bins upper_x8_low = {3'b100};
      bins upper_x8_high = {3'b101};
      bins full_x16_low = {3'b110};
      bins full_x16_high = {3'b111};
    }

    cp_completion_width: coverpoint width iff (complete) {
      bins disabled_width = {2'b00};
      bins lower_x8 = {2'b01};
      bins upper_x8 = {2'b10};
      bins full_x16 = {2'b11};
    }

    cp_idle_clear: coverpoint idle_clear { bins observed = {1}; }
    cp_early_abort: coverpoint abort_run { bins observed = {1}; }
    cp_restart_after_abort: coverpoint restart_run { bins observed = {1}; }
    cp_x16_held_with_lower_x8_request: coverpoint width_held { bins observed = {1}; }
  endgroup

  function new(string name = "PerLaneID_Generator_subscriber", uvm_component parent = null);
    super.new(name, parent);
    PerLaneID_Generator_cg = new();
  endfunction

  function bit lanes_match(PerLaneID_Generator_sequence_item t, bit upper_byte,
                           bit sending);
    logic [7:0] lane_id;
    logic [15:0] pattern;
    bit lane_enabled;
    if (t.Valid !== (sending ? 8'h0f : 8'h00) ||
        t.VLD_SER_EN !== sending || t.LANE_SER_EN !== sending)
      return 0;

    for (int lane = 0; lane < 16; lane++) begin
      lane_id = 8'(lane);
      pattern = {4'ha, lane_id, 4'ha};
      lane_enabled = sending &&
          (registered_width == 2'b11 || (lane < 8 && registered_width == 2'b01) ||
                                        (lane >= 8 && registered_width == 2'b10));
      if (t.Lanes[lane] !== (lane_enabled ?
          (upper_byte ? pattern[15:8] : pattern[7:0]) : 8'h00))
        return 0;
    end
    return 1;
  endfunction

  function void write(PerLaneID_Generator_sequence_item t);
    bit enabled, start, upper_byte, pattern_ok, idle_clear, abort_run, restart_run, width_held;
    if (t == null) begin
      `uvm_error("PERLANEID_GENERATOR_COV", "Received a null transaction")
      return;
    end

    enabled = t.PerLaneID_EN === 1'b1;
    start = enabled && enabled_cycles == 0;
    // The monitor samples outputs before the current edge updates them.
    upper_byte = enabled_cycles != 0 && ((enabled_cycles - 1) % 16 >= 8);
    pattern_ok = enabled_cycles inside {[1:TRAINING_CYCLES]} &&
                 !$isunknown(registered_width) &&
                 lanes_match(t, upper_byte, registered_width != 2'b00);
    idle_clear = !enabled && enabled_cycles == 0 &&
                 lanes_match(t, 0, 0) && t.Done_3 === 1'b0;
    abort_run = !enabled && enabled_cycles > 0 && enabled_cycles < TRAINING_CYCLES;
    restart_run = start && restart_pending;
    width_held = enabled && enabled_cycles < TRAINING_CYCLES && upper_byte &&
                 pattern_ok && registered_width == 2'b11 &&
                 t.width_degrade_LTSM_Synch == 2'b01;

    PerLaneID_Generator_cg.sample(registered_width, start, pattern_ok, upper_byte,
                                t.Done_3 === 1'b1, idle_clear, abort_run,
                                restart_run, width_held);
    if (enabled)
      enabled_cycles++;
    else begin
      enabled_cycles = 0;
      registered_width = t.width_degrade_LTSM_Synch;
    end
    if (abort_run)
      restart_pending = 1;
    else if (restart_run)
      restart_pending = 0;
  endfunction
endclass

`endif // PERLANEID_GENERATOR_SUBSCRIBER_SVH
