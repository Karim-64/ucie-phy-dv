`ifndef PER_LANE_MBRX_LFSR_SEQUENCE_SVH
`define PER_LANE_MBRX_LFSR_SEQUENCE_SVH

class per_lane_mbrx_lfsr_sequence extends per_lane_mbrx_base_sequence;
  `uvm_object_utils(per_lane_mbrx_lfsr_sequence)

  // Configuration variables
  bit                                   test_all_widths   = 1'b1;
  logic [WIDTH_DEGRADE_LENGTH-1:0]      cfg_width_degrade = All_Lanes;
  logic [ERROR_THRESHOLD_LENGTH-1:0]    cfg_threshold     = 16'd10;

  // Data buffers for the 4096-cycle LFSR comparison window
  logic [NUM_LANES-1:0] lfsr_data [Iteration_Count_LFSR];
  logic [NUM_LANES-1:0] comp_data [Iteration_Count_LFSR];

  function new(string name = "per_lane_mbrx_lfsr_sequence");
    super.new(name);
  endfunction

  // Run the 4 error scenarios (0, < threshold, == threshold, > threshold) for a given Width_Degrade setting
  virtual task run_lfsr_for_width(logic [WIDTH_DEGRADE_LENGTH-1:0] wd);
    int unsigned err_cases [4];
    err_cases[0] = 0;                  // errors == 0          (PASS)
    err_cases[1] = cfg_threshold / 2;  // errors <  threshold  (PASS)
    err_cases[2] = cfg_threshold;      // errors == threshold  (PASS)
    err_cases[3] = cfg_threshold + 1;  // errors >  threshold  (FAIL)

    set_width_degrade(wd);

    foreach (err_cases[i]) begin
      prepare_lfsr_data(err_cases[i], lfsr_data, comp_data);
      send_lfsr_pattern(lfsr_data, comp_data, cfg_threshold);
    end
  endtask

  virtual task body();
    if (test_all_widths) begin
      foreach (valid_widths[w]) begin
        run_lfsr_for_width(valid_widths[w]);
      end
    end else begin
      run_lfsr_for_width(cfg_width_degrade);
    end
  endtask
endclass

`endif // PER_LANE_MBRX_LFSR_SEQUENCE_SVH
