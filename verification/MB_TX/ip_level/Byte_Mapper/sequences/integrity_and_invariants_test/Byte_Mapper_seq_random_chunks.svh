`ifndef BYTE_MAPPER_SEQ_RANDOM_CHUNKS_SVH
`define BYTE_MAPPER_SEQ_RANDOM_CHUNKS_SVH

// -----------------------------------------------------------------------------
// Sequence: Byte_Mapper_seq_random_chunks
// V-plan BM-08_TC01 S1 (integrity_and_invariants_test):
//   >= 1000 random chunks with unique bytes, mixed widths (>= 100 per width), EN = 1
//   per chunk. Expected: every byte appears exactly once on the right lane; none lost,
//   repeated or on a disabled lane.
// -----------------------------------------------------------------------------
class Byte_Mapper_seq_random_chunks extends uvm_sequence #(Byte_Mapper_sequence_item);
  `uvm_object_utils(Byte_Mapper_seq_random_chunks)
  `uvm_declare_p_sequencer(Byte_Mapper_sequencer)

  Byte_Mapper_sequence_item req;
  int num_txn = 200;
  bit [1:0] cur_width;

  bit [63:0] [7:0] data_corner[] = '{{64{8'h00}}, {64{8'hFF}}, {64{8'hAA}}, {64{8'h55}}, {64{8'h01}}, {64{8'h10}}, 512'b1, {{32{8'h00}}, {32{8'hFF}}}, {{32{8'hFF}}, {32{8'h00}}}, 
                                    {{32{8'h00}}, {32{8'hAA}}}, {{32{8'hAA}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'h55}}}, {{32{8'h55}}, {32{8'h00}}}};

  function new(string name = "Byte_Mapper_seq_random_chunks");
    super.new(name);
  endfunction

  virtual task body();
    // TODO: implement per V-plan BM-08_TC01 S1
    req = Byte_Mapper_sequence_item::type_id::create("req");

    repeat (num_txn) begin
      // drop EN before changing width (width changes only while EN = 0)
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

      // raise EN with same width (width stable while EN = 1)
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

      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
      repeat ($urandom_range (1, 10)) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end
    end

  endtask
endclass

`endif // BYTE_MAPPER_SEQ_RANDOM_CHUNKS_SVH
