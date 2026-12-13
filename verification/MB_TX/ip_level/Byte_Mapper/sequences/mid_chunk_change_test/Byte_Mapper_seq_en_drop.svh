`ifndef BYTE_MAPPER_SEQ_EN_DROP_SVH
`define BYTE_MAPPER_SEQ_EN_DROP_SVH

// -----------------------------------------------------------------------------
// Sequence: Byte_Mapper_seq_en_drop
// V-plan BM-06_TC01 S2 [Corner] (mid_chunk_change_test):
//   drop EN at every cycle 1-65 (incl. Done_2 edges) and a 1-cycle EN glitch, then
//   raise EN with new data. Expected: outputs 0 on the next edge; the new chunk
//   starts from phase 1.
// -----------------------------------------------------------------------------
class Byte_Mapper_seq_en_drop extends uvm_sequence #(Byte_Mapper_sequence_item);
  `uvm_object_utils(Byte_Mapper_seq_en_drop)
  `uvm_declare_p_sequencer(Byte_Mapper_sequencer)

  Byte_Mapper_sequence_item req;
  int num_txn = 5;
  bit [1:0] cur_width;

  bit [63:0] [7:0] data_corner[] = '{{64{8'h00}}, {64{8'hFF}}, {64{8'hAA}}, {64{8'h55}}, {64{8'h01}}, {64{8'h10}}, 512'b1, {{32{8'h00}}, {32{8'hFF}}}, {{32{8'hFF}}, {32{8'h00}}}, 
                                    {{32{8'h00}}, {32{8'hAA}}}, {{32{8'hAA}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'h55}}}, {{32{8'h55}}, {32{8'h00}}}};

  function new(string name = "Byte_Mapper_seq_en_drop");
    super.new(name);
  endfunction

  virtual task body();
    // TODO: implement per V-plan BM-06_TC01 S2
    req = Byte_Mapper_sequence_item::type_id::create("req");

    repeat (num_txn) begin
      // drop EN before changing width (width changes only while EN = 0)
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);

      // raise EN with same width (width stable while EN = 1)
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width; lp_data_Synch inside {data_corner};}) else `uvm_fatal("SEQ", "Randomization failed")
      cur_width = req.width_degrade_LTSM_Synch;
      finish_item(req);
      p_sequencer.seqr_aport.write(req);

      // drop EN at a random cycle 1-65
      repeat ($urandom_range (1, 65)) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end

      // raise EN with same width
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width; lp_data_Synch inside {data_corner};}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
      repeat (cur_width == 2'b11 ? 32 : 64) begin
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

`endif // BYTE_MAPPER_SEQ_EN_DROP_SVH
