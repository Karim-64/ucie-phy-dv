`ifndef BYTE_MAPPER_SEQ_GAP_AND_SLOT_SWEEP_SVH
`define BYTE_MAPPER_SEQ_GAP_AND_SLOT_SWEEP_SVH

// -----------------------------------------------------------------------------
// Sequence: Byte_Mapper_seq_gap_and_slot_sweep
// V-plan BM-07_TC01 S1 [Corner] (back_to_back_chunks_test):
//   >= 200 chunks, random width and data, EN = 1 per chunk, EN = 0 between chunks;
//   width changes only inside the EN-low gap. Vary the gap (1, 2-7, 8-16 cycles)
//   and the EN-rise cycle inside the 8-cycle slot (0-7); include the same chunk twice.
//   Expected: every chunk starts from phase 1 with its own data and width, one Done_2
//   each (C-8).
// -----------------------------------------------------------------------------
class Byte_Mapper_seq_gap_and_slot_sweep extends uvm_sequence #(Byte_Mapper_sequence_item);
  `uvm_object_utils(Byte_Mapper_seq_gap_and_slot_sweep)
  `uvm_declare_p_sequencer(Byte_Mapper_sequencer)

  Byte_Mapper_sequence_item req;
  int num_txn = 200;
  int gap_choices[] = '{1, 2, 7, 16};
  bit [1:0] cur_width;

  bit [63:0] [7:0] data_corner[] = '{{64{8'h00}}, {64{8'hFF}}, {64{8'hAA}}, {64{8'h55}}, {64{8'h01}}, {64{8'h10}}, 512'b1, {{32{8'h00}}, {32{8'hFF}}}, {{32{8'hFF}}, {32{8'h00}}}, 
                                    {{32{8'h00}}, {32{8'hAA}}}, {{32{8'hAA}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'h55}}}, {{32{8'h55}}, {32{8'h00}}}};

  function new(string name = "Byte_Mapper_seq_gap_and_slot_sweep");
    super.new(name);
  endfunction

  virtual task body();
    // TODO: implement per V-plan BM-07_TC01 S1
    req = Byte_Mapper_sequence_item::type_id::create("req");

    repeat (num_txn) begin
      // drop EN before changing width (width changes only inside EN-low gap)
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);

      // vary EN-low gap
      repeat (gap_choices[$urandom_range(0, 3)]) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end

      // raise EN with same width (width stable while EN = 1)
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch != 2'b00; lp_data_Synch inside {data_corner};}) else `uvm_fatal("SEQ", "Randomization failed")
      cur_width = req.width_degrade_LTSM_Synch;
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
      repeat (cur_width == 2'b11 ? 33 : 65) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width;}) else `uvm_fatal("SEQ", "Randomization failed")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end
    end

  endtask
endclass

`endif // BYTE_MAPPER_SEQ_GAP_AND_SLOT_SWEEP_SVH
