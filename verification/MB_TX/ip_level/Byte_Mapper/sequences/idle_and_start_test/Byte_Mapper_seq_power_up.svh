`ifndef BYTE_MAPPER_SEQ_POWER_UP_SVH
`define BYTE_MAPPER_SEQ_POWER_UP_SVH

// -----------------------------------------------------------------------------
// Sequence: Byte_Mapper_seq_power_up
// V-plan BM-01_TC01 S2 [Corner] (idle_and_start_test):
//   (A) EN = 0 from time 0 with X data; (B) EN = 0 for one clock then EN = 1;
//   (C) EN = 1 from time 0 (C-7); then drop EN for one clock after a finished chunk
//   and raise it with new data. Expected: A: outputs 0 after the first clock;
//   B: normal chunk; C: recorded; new chunk starts from phase 1.
// -----------------------------------------------------------------------------
class Byte_Mapper_seq_power_up extends uvm_sequence #(Byte_Mapper_sequence_item);
  `uvm_object_utils(Byte_Mapper_seq_power_up)
  `uvm_declare_p_sequencer(Byte_Mapper_sequencer)

  Byte_Mapper_sequence_item req;
  int num_txn = 50;
  bit [1:0] cur_width;

  bit [63:0] [7:0] data_corner[] = '{{64{8'h00}}, {64{8'hFF}}, {64{8'hAA}}, {64{8'h55}}, {64{8'h01}}, {64{8'h10}}, 512'b1, {{32{8'h00}}, {32{8'hFF}}}, {{32{8'hFF}}, {32{8'h00}}}, 
                                    {{32{8'h00}}, {32{8'hAA}}}, {{32{8'hAA}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'h55}}}, {{32{8'h55}}, {32{8'h00}}}};

  function new(string name = "Byte_Mapper_seq_power_up");
    super.new(name);
  endfunction

  virtual task body();
    // TODO: implement per V-plan BM-01_TC01 S2
    req = Byte_Mapper_sequence_item::type_id::create("req");

    // case A: EN = 0 from time 0 with X data
    start_item(req);
    assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
    repeat (10) begin
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // case B: EN = 0 for one clock then EN = 1
    start_item(req);
    assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // change width during EN-low gap
    start_item(req);
    assert (req.randomize() with {BYTE_MAP_EN == 1'b0; width_degrade_LTSM_Synch inside {2'b01, 2'b10, 2'b11}; lp_data_Synch inside {data_corner};}) else `uvm_fatal("SEQ", "Randomization failed")
    cur_width = req.width_degrade_LTSM_Synch;
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // raise EN with same width
    start_item(req);
    assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width;}) else `uvm_fatal("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
    repeat (65) begin
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // case C: drop EN first before changing width (width changes only while EN = 0)
    start_item(req);
    assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    repeat (num_txn) begin
      // change width during EN-low gap
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0; width_degrade_LTSM_Synch inside {2'b01, 2'b10, 2'b11}; lp_data_Synch inside {data_corner};}) else `uvm_fatal("SEQ", "Randomization failed")
      cur_width = req.width_degrade_LTSM_Synch;
      finish_item(req);
      p_sequencer.seqr_aport.write(req);

      // raise EN with same width
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
      repeat (65) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width;}) else `uvm_fatal("SEQ", "Randomization failed")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end

      // drop EN before next width change
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // rearm: drop EN for one clock after finished chunk, then raise with new data
    start_item(req);
    assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // change width during EN-low gap
    start_item(req);
    assert (req.randomize() with {BYTE_MAP_EN == 1'b0; width_degrade_LTSM_Synch inside {2'b01, 2'b10, 2'b11}; lp_data_Synch inside {data_corner};}) else `uvm_fatal("SEQ", "Randomization failed")
    cur_width = req.width_degrade_LTSM_Synch;
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    // raise EN with same width
    start_item(req);
    assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width;}) else `uvm_fatal("SEQ", "Randomization failed")
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

  endtask
endclass

`endif // BYTE_MAPPER_SEQ_POWER_UP_SVH
