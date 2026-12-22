`ifndef BYTE_MAPPER_SEQ_WIDTH_CHANGE_BETWEEN_CHUNKS_SVH
`define BYTE_MAPPER_SEQ_WIDTH_CHANGE_BETWEEN_CHUNKS_SVH

// -----------------------------------------------------------------------------
// Sequence: Byte_Mapper_seq_width_change_between_chunks
// V-plan BM-06_TC01 S3 [Corner] (mid_chunk_change_test):
//   with EN = 0 (gap 1-70 cycles), change width to another valid code (11 / 01 /
//   10) at the first, a middle and the last cycle of the gap, then raise EN with
//   new data. Expected: the new chunk uses the new width from phase 1, byte 0,
//   with no state left from the previous chunk. Width is never changed while EN =
//   1: a mid-chunk change is illegal (C-5, C-9) and is excluded from every random
//   sequence. Changes to or from 00 are in BM02_TC01 S2.
// -----------------------------------------------------------------------------
class Byte_Mapper_seq_width_change_between_chunks extends uvm_sequence #(Byte_Mapper_sequence_item);
  `uvm_object_utils(Byte_Mapper_seq_width_change_between_chunks)
  `uvm_declare_p_sequencer(Byte_Mapper_sequencer)

  Byte_Mapper_sequence_item req;
  int num_txn = 5;
  bit [1:0] cur_width;

  bit [63:0] [7:0] data_corner[] = '{{64{8'h00}}, {64{8'hFF}}, {64{8'hAA}}, {64{8'h55}}, {64{8'h01}}, {64{8'h10}}, 512'b1, {{32{8'h00}}, {32{8'hFF}}}, {{32{8'hFF}}, {32{8'h00}}}, 
                                    {{32{8'h00}}, {32{8'hAA}}}, {{32{8'hAA}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'h55}}}, {{32{8'h55}}, {32{8'h00}}}};

  function new(string name = "Byte_Mapper_seq_width_change_between_chunks");
    super.new(name);
  endfunction

  virtual task body();
    // TODO: implement per V-plan BM-06_TC01 S3
    req = Byte_Mapper_sequence_item::type_id::create("req");

    repeat (num_txn) begin
      // start a chunk with current width
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch inside {2'b01, 2'b10, 2'b11}; lp_data_Synch inside {data_corner};}) else `uvm_fatal("SEQ", "Randomization failed")
      cur_width = req.width_degrade_LTSM_Synch;
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
      repeat ($urandom_range (1, 64)) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width;}) else `uvm_fatal("SEQ", "Randomization failed")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end

      // drop EN for gap
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);

      // change width during EN-low gap (at first, middle, last cycle of gap)
      repeat ($urandom_range (1, 70)) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b0; width_degrade_LTSM_Synch inside {2'b01, 2'b10, 2'b11};}) else `uvm_fatal("SEQ", "Randomization failed")
        cur_width = req.width_degrade_LTSM_Synch;
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end

      // raise EN with same width and new data
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width; lp_data_Synch inside {data_corner};}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
      repeat (cur_width == 2'b11 ? 33 : 65) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width;}) else `uvm_fatal("SEQ", "Randomization failed")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end

      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

  endtask
endclass

`endif // BYTE_MAPPER_SEQ_WIDTH_CHANGE_BETWEEN_CHUNKS_SVH
