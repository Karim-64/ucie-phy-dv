`ifndef PRIORITYREGISTERBLOCK_SBRX_SUBSCRIBER_SVH
`define PRIORITYREGISTERBLOCK_SBRX_SUBSCRIBER_SVH

class PriorityRegisterBlock_SBRX_subscriber extends uvm_component;
  `uvm_component_utils(PriorityRegisterBlock_SBRX_subscriber)

  PriorityRegisterBlock_SBRX_sequence_item cov_tr;
  uvm_analysis_export   #(PriorityRegisterBlock_SBRX_sequence_item) exp;
  uvm_tlm_analysis_fifo #(PriorityRegisterBlock_SBRX_sequence_item) fifo;

  // Lightweight helper signals
  int unsigned total_samples;
  int unsigned hs_cnt;
  bit [2:0]    empty_vec;
  bit [2:0]    rd_en_vec;
  bit [2:0]    last_rd_src;
  bit          has_any_xz;

  // =========================================================================
  //  PART 1: DUT FUNCTIONALITY COVERAGE (Core Architectural Features)
  // =========================================================================

  // 1.1 Reset Functionality
  covergroup cg_func_reset;
    option.per_instance = 1;

    cp_sys_rst: coverpoint cov_tr.sys_rst iff (!$isunknown(cov_tr.sys_rst)) {
      bins asserted_low    = {1'b0};
      bins deasserted_high = {1'b1};
    }

    cp_outputs_cleared: coverpoint (
      cov_tr.pl_cfg       === 32'h0  &&
      cov_tr.pl_cfg_vld   === 1'b0   &&
      rd_en_vec           === 3'b000 &&
      cov_tr.credit_decr  === 1'b0   &&
      cov_tr.clk_hs_start === 1'b0
    ) iff (cov_tr.sys_rst === 1'b0) {
      bins all_zero = {1'b1};
      illegal_bins non_zero_in_rst = {1'b0};
    }
  endgroup : cg_func_reset

  // 1.2 Source Availability & Credit Eligibility
  covergroup cg_func_source_elig;
    option.per_instance = 1;

    cp_empty_vec: coverpoint empty_vec iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins all_8_states[] = {[3'b000 : 3'b111]};
    }

    cp_avail_credit: coverpoint cov_tr.avail_credit iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins credit_0 = {1'b0};
      bins credit_1 = {1'b1};
    }

    cx_empty_x_credit: cross cp_empty_vec, cp_avail_credit;
  endgroup : cg_func_source_elig

  // 1.3 Fixed-Priority Arbitration & Read Enables
  covergroup cg_func_arbitration;
    option.per_instance = 1;

    cp_rd_en_winner: coverpoint rd_en_vec iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins idle = {3'b000};
      bins sync = {3'b100};
      bins comp = {3'b010};
      bins req  = {3'b001};
      illegal_bins multi_hot = {3'b011, 3'b101, 3'b110, 3'b111};
    }
  endgroup : cg_func_arbitration

  // 1.4 Credit Qualification & Bit[64] Accounting
  covergroup cg_func_credit;
    option.per_instance = 1;

    cp_input_bit64: coverpoint {
      cov_tr.sync_fifo_data[DATA_WIDTH],
      cov_tr.completion_pkt_data[DATA_WIDTH],
      cov_tr.request_pkt_data[DATA_WIDTH]
    } iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins all_bit64_combos[] = {[3'b000 : 3'b111]};
    }

    cp_credit_decr: coverpoint cov_tr.credit_decr iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins decr_0 = {1'b0};
      bins decr_1 = {1'b1};
    }
  endgroup : cg_func_credit

  // 1.5 Clock Gating & RDI Handshake Signals
  covergroup cg_func_clk_hs;
    option.per_instance = 1;

    cp_active_flag: coverpoint cov_tr.active_flag iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins gated_0  = {1'b0};
      bins active_1 = {1'b1};
    }

    cp_clk_hs_start: coverpoint cov_tr.clk_hs_start iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins hs_0 = {1'b0};
      bins hs_1 = {1'b1};
    }

    cp_lp_clk_ack: coverpoint cov_tr.lp_clk_ack iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins ack_0 = {1'b0};
      bins ack_1 = {1'b1};
    }

    cp_hs_states: coverpoint {cov_tr.active_flag, cov_tr.clk_hs_start, cov_tr.lp_clk_ack}
      iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins active_direct  = {3'b100};
      bins gated_idle_arb = {3'b000};
      bins hs_waiting_ack = {3'b010};
      bins hs_ack_done    = {3'b011};
    }
  endgroup : cg_func_clk_hs

  // 1.6 Datapath Chunk Output & Valid Qualification
  covergroup cg_func_datapath;
    option.per_instance = 1;

    cp_pl_cfg_vld: coverpoint cov_tr.pl_cfg_vld iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins vld_0 = {1'b0};
      bins vld_1 = {1'b1};
    }

    cp_pl_cfg_ranges: coverpoint cov_tr.pl_cfg
      iff (cov_tr.sys_rst === 1'b1 && cov_tr.pl_cfg_vld === 1'b1 && !has_any_xz) {
      bins all_zeros  = {32'h0000_0000};
      bins all_ones   = {32'hFFFF_FFFF};
      bins low_range  = {[32'h0000_0001 : 32'h3FFF_FFFF]};
      bins mid_range  = {[32'h4000_0000 : 32'hBFFF_FFFF]};
      bins high_range = {[32'hC000_0000 : 32'hFFFE_FFFF]};
    }
  endgroup : cg_func_datapath


  // =========================================================================
  //  PART 2: SIMPLE VPLAN TESTCASES COVERAGE (PR-01 through PR-10)
  // =========================================================================

  // PR-01: Reset & Initialization Tests
  covergroup cg_test_pr01_reset;
    option.per_instance = 1;

    cp_rst_transitions: coverpoint cov_tr.sys_rst iff (!$isunknown(cov_tr.sys_rst)) {
      bins rst_assert  = (1'b1 => 1'b0);
      bins rst_hold    = (1'b0 => 1'b0);
      bins rst_release = (1'b0 => 1'b1);
    }

    cp_rst_queue_state: coverpoint empty_vec iff (cov_tr.sys_rst === 1'b0 && !has_any_xz) {
      bins idle_all_empty = {3'b111};
      bins pending_queues = {[3'b000 : 3'b110]};
    }
  endgroup : cg_test_pr01_reset

  // PR-02: Source Availability Tests
  covergroup cg_test_pr02_src_avail;
    option.per_instance = 1;

    cp_availability_modes: coverpoint empty_vec iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins all_empty   = {3'b111};
      bins sync_only   = {3'b011};
      bins comp_only   = {3'b101};
      bins req_only    = {3'b110};
      bins multi_avail = {3'b000, 3'b001, 3'b010, 3'b100};
    }
  endgroup : cg_test_pr02_src_avail

  // PR-03: Arbitration & Priority Contention Tests
  covergroup cg_test_pr03_arbitration;
    option.per_instance = 1;

    cp_contention: coverpoint {empty_vec, cov_tr.avail_credit} iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins three_way      = {4'b000_1};
      bins pair_sync_comp = {4'b001_1};
      bins pair_sync_req  = {4'b010_1};
      bins pair_comp_req  = {4'b100_1, 4'b100_0};
      bins cred0_comp_win = {4'b000_0, 4'b001_0};
    }
  endgroup : cg_test_pr03_arbitration

  // PR-04: Credit Qualification Tests
  covergroup cg_test_pr04_credit;
    option.per_instance = 1;

    cp_credit_scenarios: coverpoint {empty_vec, cov_tr.avail_credit} iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins sync_req_blocked   = {4'b010_0, 4'b011_0, 4'b110_0};
      bins comp_unconditional = {4'b000_0, 4'b001_0, 4'b100_0, 4'b101_0};
      bins credit_enabled     = {4'b000_1, 4'b011_1, 4'b110_1};
    }

    cp_same_payload_diff_b64: coverpoint (
      cov_tr.sync_fifo_data[DATA_WIDTH-1:0]      == cov_tr.completion_pkt_data[DATA_WIDTH-1:0] &&
      cov_tr.completion_pkt_data[DATA_WIDTH-1:0] == cov_tr.request_pkt_data[DATA_WIDTH-1:0]
    ) iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins distinct_payloads  = {1'b0};
      bins identical_payloads = {1'b1};
    }
  endgroup : cg_test_pr04_credit

  // PR-05: Clock Gating & Handshake Tests
  covergroup cg_test_pr05_clk_hs;
    option.per_instance = 1;

    cp_active_toggle: coverpoint cov_tr.active_flag iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins active_1    = {1'b1};
      bins gated_0     = {1'b0};
      bins rise_0_to_1 = (1'b0 => 1'b1);
      bins drop_1_to_0 = (1'b1 => 1'b0);
    }

    cp_hs_wait_delay: coverpoint hs_cnt
      iff (cov_tr.sys_rst === 1'b1 && cov_tr.clk_hs_start === 1'b1 && cov_tr.lp_clk_ack === 1'b1) {
      bins normal_1_15cyc  = {[1:15]};
      bins timeout_80_plus = {[80:5000]};
    }
  endgroup : cg_test_pr05_clk_hs

  // PR-06: Data Integrity & Structured Pattern Tests
  covergroup cg_test_pr06_data;
    option.per_instance = 1;

    cp_special_chunks: coverpoint cov_tr.pl_cfg
      iff (cov_tr.sys_rst === 1'b1 && cov_tr.pl_cfg_vld === 1'b1 && !has_any_xz) {
      bins all_zeros = {32'h0000_0000};
      bins all_ones  = {32'hFFFF_FFFF};
      bins alt_aaaa  = {32'hAAAA_AAAA};
      bins alt_5555  = {32'h5555_5555};
      bins edge_lsb  = {32'h0000_0001};
      bins edge_msb  = {32'h8000_0000};
    }

    cp_walking_chunks: coverpoint {$onehot(cov_tr.pl_cfg), $onehot(~cov_tr.pl_cfg)}
      iff (cov_tr.sys_rst === 1'b1 && cov_tr.pl_cfg_vld === 1'b1 && !has_any_xz) {
      bins walking_1_chunk = {2'b10};
      bins walking_0_chunk = {2'b01};
    }

    cp_halfword_rel: coverpoint {
      (cov_tr.sync_fifo_data[63:32] == cov_tr.sync_fifo_data[31:0]),
      (cov_tr.sync_fifo_data[63:32] == ~cov_tr.sync_fifo_data[31:0])
    } iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins distinct_halves = {2'b00};
      bins equal_halves    = {2'b10};
      bins inverted_halves = {2'b01};
    }
  endgroup : cg_test_pr06_data

  // PR-07: Output Validity & Framing Protocol Tests
  covergroup cg_test_pr07_proto;
    option.per_instance = 1;

    cp_vld_framing: coverpoint cov_tr.pl_cfg_vld iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins idle_gap       = (1'b0 => 1'b0);
      bins chunk1_start   = (1'b0 => 1'b1);
      bins two_chunk_pair = (1'b1 => 1'b1);
      bins pkt_complete   = (1'b1 => 1'b0);
    }
  endgroup : cg_test_pr07_proto

  // PR-08: Source Switching & Ordering Tests
  covergroup cg_test_pr08_ordering;
    option.per_instance = 1;

    cp_src_switches: coverpoint {last_rd_src, rd_en_vec}
      iff (cov_tr.sys_rst === 1'b1 && rd_en_vec != 3'b000 && last_rd_src != 3'b000 && !has_any_xz) {
      bins sync_to_comp = {6'b100_010};
      bins comp_to_sync = {6'b010_100};
      bins sync_to_req  = {6'b100_001};
      bins req_to_sync  = {6'b001_100};
      bins comp_to_req  = {6'b010_001};
      bins req_to_comp  = {6'b001_010};
    }
  endgroup : cg_test_pr08_ordering

  // PR-09: Long-Run Stress Tests
  covergroup cg_test_pr09_stress;
    option.per_instance = 1;

    cp_empty_s: coverpoint empty_vec iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins e[] = {[3'b000 : 3'b111]};
    }
    cp_cred_s: coverpoint cov_tr.avail_credit iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins c[] = {1'b0, 1'b1};
    }
    cp_act_s: coverpoint cov_tr.active_flag iff (cov_tr.sys_rst === 1'b1 && !has_any_xz) {
      bins a[] = {1'b0, 1'b1};
    }
    cx_stress_space: cross cp_empty_s, cp_cred_s, cp_act_s;

    cp_cycle_volume: coverpoint total_samples {
      bins cycles_1k       = {[1000:4999]};
      bins cycles_5k       = {[5000:9999]};
      bins cycles_10k_plus = {[10000:10000000]};
    }
  endgroup : cg_test_pr09_stress

  // PR-10: Diagnostic Error Injection Tests (weight = 0 so normal tests stay 100%)
  covergroup cg_test_pr10_diag;
    option.per_instance = 1;
    option.weight       = 0;

    cp_xz_injected: coverpoint has_any_xz {
      bins clean_2state = {1'b0};
      bins xz_seen      = {1'b1};
    }
  endgroup : cg_test_pr10_diag

  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "PriorityRegisterBlock_SBRX_subscriber", uvm_component parent = null);
    super.new(name, parent);
    exp   = new("exp", this);
    fifo  = new("fifo", this);

    // Part 1: Functionality Covergroups
    cg_func_reset       = new();
    cg_func_source_elig = new();
    cg_func_arbitration = new();
    cg_func_credit      = new();
    cg_func_clk_hs      = new();
    cg_func_datapath    = new();

    // Part 2: Testcases Covergroups
    cg_test_pr01_reset       = new();
    cg_test_pr02_src_avail   = new();
    cg_test_pr03_arbitration = new();
    cg_test_pr04_credit      = new();
    cg_test_pr05_clk_hs      = new();
    cg_test_pr06_data        = new();
    cg_test_pr07_proto       = new();
    cg_test_pr08_ordering    = new();
    cg_test_pr09_stress      = new();
    cg_test_pr10_diag        = new();

    total_samples = 0;
    hs_cnt        = 0;
    last_rd_src   = 3'b000;
  endfunction : new

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    exp.connect(fifo.analysis_export);
  endfunction : connect_phase

  task run_phase(uvm_phase phase);
    PriorityRegisterBlock_SBRX_sequence_item t;
    super.run_phase(phase);
    forever begin
      fifo.get(t);
      sample_item(t);
    end
  endtask : run_phase

  // -------------------------------------------------------------------------
  //  Simple Direct Sampling
  // -------------------------------------------------------------------------
  function void sample_item(PriorityRegisterBlock_SBRX_sequence_item t);
    if (t == null) begin
      `uvm_error("PRIORITYREGISTERBLOCK_SBRX_COV", "Received a null transaction")
      return;
    end

    cov_tr     = t;
    empty_vec  = {t.sync_fifo_empty, t.completion_pkt_empty, t.request_pkt_empty};
    rd_en_vec  = {t.sync_rd_en, t.completion_rd_en, t.request_rd_en};
    has_any_xz = $isunknown({t.sys_rst, empty_vec, t.avail_credit, t.active_flag, t.lp_clk_ack}) ||
                 $isunknown({t.sync_fifo_data, t.completion_pkt_data, t.request_pkt_data});
    total_samples++;

    if (t.sys_rst === 1'b1 && t.clk_hs_start === 1'b1)
      hs_cnt++;

    // Sample Part 1: Functionality Coverage
    cg_func_reset.sample();
    cg_func_source_elig.sample();
    cg_func_arbitration.sample();
    cg_func_credit.sample();
    cg_func_clk_hs.sample();
    cg_func_datapath.sample();

    // Sample Part 2: Testcases Coverage
    cg_test_pr01_reset.sample();
    cg_test_pr02_src_avail.sample();
    cg_test_pr03_arbitration.sample();
    cg_test_pr04_credit.sample();
    cg_test_pr05_clk_hs.sample();
    cg_test_pr06_data.sample();
    cg_test_pr07_proto.sample();
    cg_test_pr08_ordering.sample();
    cg_test_pr09_stress.sample();
    cg_test_pr10_diag.sample();

    if (t.sys_rst !== 1'b1 || t.clk_hs_start !== 1'b1 || t.lp_clk_ack === 1'b1)
      hs_cnt = 0;

    if (t.sys_rst !== 1'b1)
      last_rd_src = 3'b000;
    else if (rd_en_vec != 3'b000)
      last_rd_src = rd_en_vec;
  endfunction : sample_item

  // -------------------------------------------------------------------------
  //  Report Phase: Split Summary of Functionality Coverage vs Tests Coverage
  // -------------------------------------------------------------------------
  function void report_phase(uvm_phase phase);
    real func_cov_total;
    real test_cov_total;
    super.report_phase(phase);

    func_cov_total = (
      cg_func_reset.get_inst_coverage()       +
      cg_func_source_elig.get_inst_coverage() +
      cg_func_arbitration.get_inst_coverage() +
      cg_func_credit.get_inst_coverage()      +
      cg_func_clk_hs.get_inst_coverage()      +
      cg_func_datapath.get_inst_coverage()
    ) / 6.0;

    test_cov_total = (
      cg_test_pr01_reset.get_inst_coverage()       +
      cg_test_pr02_src_avail.get_inst_coverage()   +
      cg_test_pr03_arbitration.get_inst_coverage() +
      cg_test_pr04_credit.get_inst_coverage()      +
      cg_test_pr05_clk_hs.get_inst_coverage()      +
      cg_test_pr06_data.get_inst_coverage()        +
      cg_test_pr07_proto.get_inst_coverage()       +
      cg_test_pr08_ordering.get_inst_coverage()    +
      cg_test_pr09_stress.get_inst_coverage()
    ) / 9.0;

    `uvm_info("COV_REPORT", "============================================================", UVM_NONE)
    `uvm_info("COV_REPORT", "       PriorityRegisterBlock_SBRX COVERAGE SUMMARY          ", UVM_NONE)
    `uvm_info("COV_REPORT", "============================================================", UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf(" Total Cycles Sampled        : %0d", total_samples), UVM_NONE)
    `uvm_info("COV_REPORT", "------------------------------------------------------------", UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf(" [1] FUNCTIONALITY COVERAGE  : %6.2f%%", func_cov_total), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_func_reset         : %6.2f%%", cg_func_reset.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_func_source_elig   : %6.2f%%", cg_func_source_elig.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_func_arbitration   : %6.2f%%", cg_func_arbitration.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_func_credit        : %6.2f%%", cg_func_credit.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_func_clk_hs        : %6.2f%%", cg_func_clk_hs.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_func_datapath      : %6.2f%%", cg_func_datapath.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", "------------------------------------------------------------", UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf(" [2] TESTS COVERAGE (PR01-09): %6.2f%%", test_cov_total), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_test_pr01_reset    : %6.2f%%", cg_test_pr01_reset.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_test_pr02_src_avail: %6.2f%%", cg_test_pr02_src_avail.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_test_pr03_arb      : %6.2f%%", cg_test_pr03_arbitration.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_test_pr04_credit   : %6.2f%%", cg_test_pr04_credit.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_test_pr05_clk_hs   : %6.2f%%", cg_test_pr05_clk_hs.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_test_pr06_data     : %6.2f%%", cg_test_pr06_data.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_test_pr07_proto    : %6.2f%%", cg_test_pr07_proto.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_test_pr08_ordering : %6.2f%%", cg_test_pr08_ordering.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_test_pr09_stress   : %6.2f%%", cg_test_pr09_stress.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", $sformatf("     - cg_test_pr10_diag(w=0): %6.2f%%", cg_test_pr10_diag.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV_REPORT", "============================================================", UVM_NONE)
  endfunction : report_phase

endclass : PriorityRegisterBlock_SBRX_subscriber

`endif // PRIORITYREGISTERBLOCK_SBRX_SUBSCRIBER_SVH
