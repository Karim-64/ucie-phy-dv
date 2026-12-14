`timescale 1ns/1ps

// Independent pin-level checks. This top can inject Done pulses without changing
// the ordinary UVM regression or relying on the scoreboard's state model.
module TX_Controller_contract_tb;
  localparam logic [4:0] VALTRAIN = 5'd5, PERLANE = 5'd6, LFSR = 5'd9, ACTIVE = 5'd22;
  bit MB_CLK;
  bit RST_n = 1'b1;
  logic [4:0] Opcode_Synch = 0;
  logic Start_LTSM_Synch = 0;
  logic EMPTY = 1, EMPTY_2 = 1;
  logic [1:0] width_degrade_LTSM_Synch = 2'b11;
  logic [2:0] injected_done = 0;
  bit inject_done;
  wire [2:0] bfm_done;
  wire [2:0] done = inject_done ? injected_done : bfm_done;
  wire Done_1 = done[0], Done_2 = done[1], Done_3 = done[2];
  wire VALTRAIN_EN, BYTE_MAP_EN, PerLaneID_EN, PN_EN, Scramble_EN;
  wire [1:0] SEL_1;
  wire SEL_2, SEL_5, End_LTSM, RD_EN, RD_EN_2;

  always #5ns MB_CLK = ~MB_CLK;
  TX_Controller dut (.*);
  VALTRAIN_Generator_bfm valid_bfm (MB_CLK, VALTRAIN_EN, bfm_done[0]);
  Byte_Mapper_bfm mapper_bfm (MB_CLK, BYTE_MAP_EN, width_degrade_LTSM_Synch, bfm_done[1]);
  PerLaneID_Generator_bfm lane_bfm (MB_CLK, PerLaneID_EN, bfm_done[2]);

  task automatic step();
    @(posedge MB_CLK);
    #1ns; // Observe registered outputs after nonblocking assignments settle.
  endtask

  function automatic logic [3:0] mode_enables();
    return {VALTRAIN_EN, PerLaneID_EN, PN_EN, BYTE_MAP_EN};
  endfunction

  function automatic int expected_end_cycle(logic [4:0] opcode, logic [1:0] width);
    // Count from the first rising edge that samples the datapath enable high.
    case (opcode)
      VALTRAIN: return 1025;
      PERLANE: return 2049;
      LFSR: return 4097;
      ACTIVE: return width == 2'b11 ? 33 : 65;
      default: return 0;
    endcase
  endfunction

  task automatic reset_between_edges();
    // Assert while the clock is low and check the datapath before the next edge.
    @(negedge MB_CLK);
    #1ns;
    RST_n = 0;
    Opcode_Synch = 0;
    Start_LTSM_Synch = 0;
    EMPTY = 1;
    EMPTY_2 = 1;
    injected_done = 0;
    #1ns;
    if ({mode_enables(), Scramble_EN, SEL_1, SEL_2, RD_EN, RD_EN_2} !== 10'b0)
      $fatal(1, "RESET_ASYNC: datapath controls did not settle before the next rising edge");
    repeat (2) step();
    if (End_LTSM !== 1'b0)
      $fatal(1, "RESET_END: End_LTSM did not clear during reset");
    @(negedge MB_CLK);
    RST_n = 1;
    step();
    if ({mode_enables(), End_LTSM} !== 5'b0)
      $fatal(1, "RESET_RECOVERY: stale mode or End_LTSM on release");
  endtask

  task automatic start_operation(logic [4:0] opcode, logic [1:0] width, bit use_fifo2 = 0);
    logic [3:0] expected_mode;
    @(negedge MB_CLK);
    Opcode_Synch = opcode;
    width_degrade_LTSM_Synch = width;
    Start_LTSM_Synch = opcode != ACTIVE;
    EMPTY = opcode != ACTIVE || use_fifo2;
    EMPTY_2 = opcode != ACTIVE || !use_fifo2;
    step();
    case (opcode)
      VALTRAIN: expected_mode = 4'b1000;
      PERLANE: expected_mode = 4'b0100;
      LFSR: expected_mode = 4'b0010;
      ACTIVE: expected_mode = 4'b0001;
      default: $fatal(1, "Unknown contract test opcode %0d", opcode);
    endcase
    if (mode_enables() !== expected_mode || End_LTSM !== 1'b0 ||
        (opcode == ACTIVE && SEL_5 !== use_fifo2))
      $fatal(1, "ENTRY: opcode=%0d width=%b fifo2=%b mode=%b End=%b SEL_5=%b",
             opcode, width, use_fifo2, mode_enables(), End_LTSM, SEL_5);
    @(negedge MB_CLK);
    Start_LTSM_Synch = 0;
    EMPTY = 1;
    EMPTY_2 = 1;
  endtask

  task automatic finish_at(logic [4:0] opcode, int expected_cycle);
    for (int cycle = 1; cycle <= expected_cycle; cycle++) begin
      step();
      if (opcode == LFSR && cycle < expected_cycle &&
          {PN_EN, Scramble_EN, SEL_1} !== {1'b1, (cycle < expected_cycle - 1), 2'b11})
        $fatal(1, "LFSR_PHASE: wrong PN, scrambling or mux at enabled cycle %0d", cycle);
      if (End_LTSM !== (cycle == expected_cycle))
        $fatal(1, "END_TIMING: opcode=%0d expected End at %0d, observed %b at cycle %0d",
               opcode, expected_cycle, End_LTSM, cycle);
    end
    if ({mode_enables(), Scramble_EN, SEL_1, SEL_2, RD_EN, RD_EN_2} !== 10'b0)
      $fatal(1, "END_OUTPUTS: datapath controls still enabled for opcode %0d", opcode);
    step();
    if (End_LTSM !== 1'b0)
      $fatal(1, "END_PULSE: End_LTSM lasted more than one clock for opcode %0d", opcode);
  endtask

  task automatic check_fifo_priority();
    @(negedge MB_CLK);
    Opcode_Synch = ACTIVE;
    EMPTY = 0;
    EMPTY_2 = 0;
    #1ns;
    if ({RD_EN, RD_EN_2, SEL_5} !== 3'b100)
      $fatal(1, "FIFO_PRIORITY: both FIFOs ready, expected {RD_EN,RD_EN_2,SEL_5}=100, got %b",
             {RD_EN, RD_EN_2, SEL_5});
    step();
    if (SEL_5 !== 1'b0)
      $fatal(1, "FIFO_PRIORITY: FIFO 1 selection lost on ACTIVE entry");
    reset_between_edges();
  endtask

  task automatic check_reset_recovery(logic [4:0] opcode, logic [1:0] width);
    int end_cycle = expected_end_cycle(opcode, width);
    int offsets[3] = '{0, end_cycle/2, end_cycle-2};
    foreach (offsets[phase_index]) begin
      start_operation(opcode, width);
      repeat (offsets[phase_index]) step();
      reset_between_edges();
      // Restart ACTIVE from the other FIFO to expose a stale SEL_5.
      start_operation(opcode, width, opcode == ACTIVE);
      finish_at(opcode, end_cycle);
    end
  endtask

  task automatic check_done_sources(logic [4:0] opcode);
    // Existing RTL accepts the global OR, including nonmatching and simultaneous pulses.
    // These are characterization checks until the interface owner confirms the policy.
    for (int mask = 1; mask < 8; mask++) begin
      inject_done = 1;
      start_operation(opcode, 2'b11);
      step();
      if (End_LTSM !== 1'b0)
        $fatal(1, "DONE_SOURCE: premature End for opcode %0d", opcode);
      @(negedge MB_CLK);
      injected_done = mask[2:0];
      step();
      if (End_LTSM !== 1'b1)
        $fatal(1, "DONE_SOURCE: opcode=%0d Done=%b did not raise End on acceptance edge",
               opcode, injected_done);
      @(negedge MB_CLK);
      injected_done = 0;
      step();
      if (End_LTSM !== 1'b0)
        $fatal(1, "DONE_SOURCE: opcode=%0d Done=%b left End asserted", opcode, mask[2:0]);
    end
    inject_done = 0;
  endtask

  task automatic check_back_to_back();
    logic [4:0] opcodes[4] = '{VALTRAIN, PERLANE, LFSR, ACTIVE};
    logic [4:0] opcode;
    logic [1:0] width;
    bit fifo2;

    // Every command starts after the last End pulse clears, without a reset.
    // Randomize operation order, width and FIFO selection under the recorded seed.
    repeat (8) begin
      opcode = opcodes[$urandom_range(3)];
      width = 2'($urandom_range(3, opcode == VALTRAIN ? 0 : 1));
      fifo2 = opcode == ACTIVE && $urandom_range(1);
      start_operation(opcode, width, fifo2);
      finish_at(opcode, expected_end_cycle(opcode, width));
    end
  endtask

  initial begin
    string selected_case;
    if (!$value$plusargs("CASE=%s", selected_case))
      selected_case = "all";
    reset_between_edges();

    case (selected_case)
      "fifo": check_fifo_priority();
      "done": begin
        start_operation(VALTRAIN, 2'b11);
        finish_at(VALTRAIN, expected_end_cycle(VALTRAIN, 2'b11));
      end
      "lfsr": begin
        start_operation(LFSR, 2'b11);
        finish_at(LFSR, expected_end_cycle(LFSR, 2'b11));
      end
      "all": begin
        check_fifo_priority();
        check_reset_recovery(VALTRAIN, 2'b00);
        check_reset_recovery(PERLANE, 2'b11);
        check_reset_recovery(LFSR, 2'b11);
        check_reset_recovery(ACTIVE, 2'b11);
        start_operation(ACTIVE, 2'b01);
        finish_at(ACTIVE, expected_end_cycle(ACTIVE, 2'b01));
        start_operation(ACTIVE, 2'b10, 1);
        finish_at(ACTIVE, expected_end_cycle(ACTIVE, 2'b10));
        check_done_sources(VALTRAIN);
        check_done_sources(PERLANE);
        check_done_sources(LFSR);
        check_done_sources(ACTIVE);
        check_back_to_back();
      end
      default: $fatal(1, "Unknown contract test case: %s", selected_case);
    endcase
    $display("TX_CONTROLLER_CONTRACT_PASS case=%s", selected_case);
    $finish;
  end

  initial begin
    #1ms;
    $fatal(1, "CONTRACT_TIMEOUT: pin-level test did not complete");
  end
endmodule
