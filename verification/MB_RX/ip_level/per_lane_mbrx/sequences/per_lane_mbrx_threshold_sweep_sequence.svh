`ifndef PER_LANE_MBRX_THRESHOLD_SWEEP_SEQUENCE_SVH
`define PER_LANE_MBRX_THRESHOLD_SWEEP_SEQUENCE_SVH

class per_lane_mbrx_threshold_sweep_sequence extends per_lane_mbrx_base_sequence;
  `uvm_object_utils(per_lane_mbrx_threshold_sweep_sequence)

  // Sweep values for Error_Threshold: 0, 1, 100, and 4095
  logic [ERROR_THRESHOLD_LENGTH-1:0] thresholds [4] = '{16'd0, 16'd1, 16'd100, 16'd4095};
  logic [WIDTH_DEGRADE_LENGTH-1:0]   cfg_width_degrade = All_Lanes;

  logic [NUM_LANES-1:0] lfsr_data [Iteration_Count_LFSR];
  logic [NUM_LANES-1:0] comp_data [Iteration_Count_LFSR];

  function new(string name = "per_lane_mbrx_threshold_sweep_sequence");
    super.new(name);
  endfunction

  virtual task body();
    set_width_degrade(cfg_width_degrade);

    foreach (thresholds[i]) begin
      logic [ERROR_THRESHOLD_LENGTH-1:0] th = thresholds[i];

      // 1. Total_Errors < Error_Threshold (only applicable when threshold > 0) -> PASS (0)
      if (th > 0) begin
        prepare_lfsr_data(th - 1, lfsr_data, comp_data);
        send_lfsr_pattern(lfsr_data, comp_data, th);
      end

      // 2. Total_Errors == Error_Threshold -> PASS (0)
      prepare_lfsr_data(th, lfsr_data, comp_data);
      send_lfsr_pattern(lfsr_data, comp_data, th);

      // 3. Total_Errors == Error_Threshold + 1 -> FAIL (1)
      prepare_lfsr_data(th + 1, lfsr_data, comp_data);
      send_lfsr_pattern(lfsr_data, comp_data, th);
    end
  endtask
endclass

`endif // PER_LANE_MBRX_THRESHOLD_SWEEP_SEQUENCE_SVH
