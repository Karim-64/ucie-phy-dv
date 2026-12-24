`ifndef ALL_LANES_DESERIALIZERS_MBRX_SCOREBOARD_SVH
`define ALL_LANES_DESERIALIZERS_MBRX_SCOREBOARD_SVH

class all_lanes_deserializers_mbrx_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(all_lanes_deserializers_mbrx_scoreboard)

  uvm_analysis_export#(all_lanes_deserializers_mbrx_sequence_item)   sb_aimp;
  uvm_tlm_analysis_fifo#(all_lanes_deserializers_mbrx_sequence_item) sb_fifo;

  logic [W_D_SIZE-1:0] exp_out;
  int match_count = 0;
  int mismatch_count = 0;
  int total_transactions = 0;

  function new(string name = "all_lanes_deserializers_mbrx_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_aimp = new("sb_aimp", this);
    sb_fifo = new("sb_fifo", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sb_aimp.connect(sb_fifo.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    all_lanes_deserializers_mbrx_sequence_item t;
    super.run_phase(phase);

    // Drop the initial pre-stimulus transaction sampled before the driver drives inputs
    sb_fifo.get(t);

    forever begin
      sb_fifo.get(t);
      total_transactions++;

      // Async reset clears DUT outputs immediately before the current sample
      if (!t.RST_n)
        exp_out = '0;

      // 1. Check current sampled output against expected output
      if (exp_out !== t.All_Lanes) begin
        `uvm_error("SB_MISMATCH", $sformatf(
          "Mismatch at Transaction %0d! Expected All_Lanes: %h | Actual All_Lanes: %h",
          total_transactions, exp_out, t.All_Lanes))
        mismatch_count++;
      end else begin
        match_count++;
      end

      // 2. Compute next expected output for the following clock edge
      if (t.RST_n) begin
        if (t.Deserializer_EN1) begin
          for (int i = 0, j = 0; i < (W_D_SIZE/2); i = i + FRAME_LENGTH, j++) begin
            exp_out[i +: FRAME_LENGTH] = {t.Data_Lanes[j], exp_out[i+1 +: FRAME_LENGTH-1]};
          end
        end else begin
          exp_out[(W_D_SIZE/2)-1:0] = '0;
        end

        if (t.Deserializer_EN2) begin
          for (int i = (W_D_SIZE/2), j = (NUM_LANES/2); i < W_D_SIZE; i = i + FRAME_LENGTH, j++) begin
            exp_out[i +: FRAME_LENGTH] = {t.Data_Lanes[j], exp_out[i+1 +: FRAME_LENGTH-1]};
          end
        end else begin
          exp_out[W_D_SIZE-1:(W_D_SIZE/2)] = '0;
        end
      end
    end
  endtask

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SB_REPORT", "--------------------------------------------------", UVM_NONE)
    `uvm_info("SB_REPORT", "All_Lanes_Deserializers Scoreboard Statistics:", UVM_NONE)
    `uvm_info("SB_REPORT", $sformatf("Total Transactions: %0d", total_transactions), UVM_NONE)
    `uvm_info("SB_REPORT", $sformatf("Matches:            %0d", match_count), UVM_NONE)
    `uvm_info("SB_REPORT", $sformatf("Mismatches:         %0d", mismatch_count), UVM_NONE)
    `uvm_info("SB_REPORT", "--------------------------------------------------", UVM_NONE)

    if (mismatch_count > 0) begin
      `uvm_error("SB_FAIL", "Scoreboard detected mismatches during simulation.")
    end else begin
      `uvm_info("SB_PASS", "All Deserializer checks passed successfully!", UVM_NONE)
    end
  endfunction
endclass

`endif // ALL_LANES_DESERIALIZERS_MBRX_SCOREBOARD_SVH
