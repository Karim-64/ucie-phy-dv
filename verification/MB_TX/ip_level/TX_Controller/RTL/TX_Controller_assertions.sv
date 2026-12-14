module TX_Controller_assertions (
  input logic       MB_CLK,
  input logic       RST_n,
  input logic [4:0] Opcode_Synch,
  input logic       Start_LTSM_Synch,
  input logic       Done_1,
  input logic       Done_2,
  input logic       Done_3,
  input logic       EMPTY,
  input logic       EMPTY_2,
  input logic [1:0] width_degrade_LTSM_Synch,
  input logic       VALTRAIN_EN,
  input logic       BYTE_MAP_EN,
  input logic       PerLaneID_EN,
  input logic       PN_EN,
  input logic       Scramble_EN,
  input logic [1:0] SEL_1,
  input logic       SEL_2,
  input logic       SEL_5,
  input logic       End_LTSM,
  input logic       RD_EN,
  input logic       RD_EN_2
);
  // test reset clears all signals
  always_comb begin
    if (~RST_n) begin
      reset_clears_datapath: assert final (~VALTRAIN_EN && ~PerLaneID_EN && ~BYTE_MAP_EN && ~PN_EN &&~Scramble_EN && SEL_1 == 2'b00 && ~SEL_2);
    end
  end

  // enable only 1 training mode
  // use onehot0 so that having all signals disabled (idle state) is valid
  property modes_are_exclusive_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      $onehot0({VALTRAIN_EN, PerLaneID_EN, BYTE_MAP_EN, PN_EN});
  endproperty
  modes_are_exclusive: assert property (modes_are_exclusive_p);
  cover_modes_are_exclusive: cover property (modes_are_exclusive_p);

  // check for the mux selection for each operation
  property valtrain_outputs_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      VALTRAIN_EN |-> SEL_1 == 2'b00 && ~SEL_2 && ~Scramble_EN;
  endproperty
  valtrain_outputs: assert property (valtrain_outputs_p);
  cover_valtrain_outputs: cover property (valtrain_outputs_p);

  property perlaneid_outputs_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      PerLaneID_EN |-> SEL_1 == 2'b10 && SEL_2 && ~Scramble_EN;
  endproperty
  perlaneid_outputs: assert property (perlaneid_outputs_p);
  cover_perlaneid_outputs: cover property (perlaneid_outputs_p);

  property lfsr_outputs_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      PN_EN |-> SEL_1 == 2'b11 && ~SEL_2 && ~RD_EN && ~RD_EN_2;
  endproperty
  lfsr_outputs: assert property (lfsr_outputs_p);
  cover_lfsr_outputs: cover property (lfsr_outputs_p);

  property active_outputs_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      BYTE_MAP_EN |-> SEL_1 == 2'b01 && ~SEL_2 && ~RD_EN && ~RD_EN_2;
  endproperty
  active_outputs: assert property (active_outputs_p);
  cover_active_outputs: cover property (active_outputs_p);

  // check that its not allowed to enable the 2 fifos in the same time 
  property fifo_reads_are_exclusive_p;
    @(posedge MB_CLK) disable iff (~RST_n) ~(RD_EN && RD_EN_2);
  endproperty
  fifo_reads_are_exclusive: assert property (fifo_reads_are_exclusive_p);
  cover_fifo_reads_are_exclusive: cover property (fifo_reads_are_exclusive_p);
  // check that when in the active state and both FIFOs are not empty, priority is given to the first fifo
  property fifo1_has_priority_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      (~(VALTRAIN_EN || PerLaneID_EN || BYTE_MAP_EN || PN_EN || End_LTSM) &&
       Opcode_Synch == 5'b10110 && width_degrade_LTSM_Synch != 2'b00 &&
       ~EMPTY && ~EMPTY_2) |-> RD_EN && ~RD_EN_2;
  endproperty
  fifo1_has_priority: assert property (fifo1_has_priority_p);
  cover_fifo1_has_priority: cover property (fifo1_has_priority_p);

  property fifo1_read_selects_fifo1_p;
    @(posedge MB_CLK) disable iff (~RST_n) RD_EN |-> ~EMPTY && ~SEL_5;
  endproperty
  fifo1_read_selects_fifo1: assert property (fifo1_read_selects_fifo1_p);
  cover_fifo1_read_selects_fifo1: cover property (fifo1_read_selects_fifo1_p);

  property fifo2_read_selects_fifo2_p;
    @(posedge MB_CLK) disable iff (~RST_n) RD_EN_2 |-> EMPTY && ~EMPTY_2 && SEL_5;
  endproperty
  fifo2_read_selects_fifo2: assert property (fifo2_read_selects_fifo2_p);
  cover_fifo2_read_selects_fifo2: cover property (fifo2_read_selects_fifo2_p);

  // check that each done should trigger the end signal
  property valtrain_done_raises_end_ltsm_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      VALTRAIN_EN && Done_1 |=> End_LTSM;
  endproperty
  valtrain_done_raises_end_ltsm: assert property (valtrain_done_raises_end_ltsm_p);
  cover_valtrain_done_raises_end_ltsm: cover property (valtrain_done_raises_end_ltsm_p);

  property perlaneid_done_raises_end_ltsm_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      PerLaneID_EN && Done_3 |=> End_LTSM;
  endproperty
  perlaneid_done_raises_end_ltsm: assert property (perlaneid_done_raises_end_ltsm_p);
  cover_perlaneid_done_raises_end_ltsm: cover property (perlaneid_done_raises_end_ltsm_p);

  property active_done_raises_end_ltsm_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      BYTE_MAP_EN && Done_2 |=> End_LTSM;
  endproperty
  active_done_raises_end_ltsm: assert property (active_done_raises_end_ltsm_p);
  cover_active_done_raises_end_ltsm: cover property (active_done_raises_end_ltsm_p);

  // teh pn only cycle is followed by completion
  property lfsr_finishes_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      PN_EN && ~Scramble_EN |=> End_LTSM;
  endproperty
  lfsr_finishes: assert property (lfsr_finishes_p);
  cover_lfsr_finishes: cover property (lfsr_finishes_p);

  // check thet end signal fired for only one cycle
  property end_ltsm_is_one_cycle_p;
    @(posedge MB_CLK) disable iff (~RST_n)
      End_LTSM |=> ~End_LTSM;
  endproperty
  end_ltsm_is_one_cycle: assert property (end_ltsm_is_one_cycle_p);
  cover_end_ltsm_is_one_cycle: cover property (end_ltsm_is_one_cycle_p);
endmodule
