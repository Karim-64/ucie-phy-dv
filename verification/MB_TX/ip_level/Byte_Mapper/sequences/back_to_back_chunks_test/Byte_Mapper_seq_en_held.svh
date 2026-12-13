`ifndef BYTE_MAPPER_SEQ_EN_HELD_SVH
`define BYTE_MAPPER_SEQ_EN_HELD_SVH

// -----------------------------------------------------------------------------
// Sequence: Byte_Mapper_seq_en_held
// V-plan BM-07_TC01 S2 [Corner] (back_to_back_chunks_test):
//   EN = 1 for more than 65 cycles at each width. Expected: first chunk mapped, then
//   behaviour per C-1 (RTL: idle). Diagnostic until C-1 is closed.
// -----------------------------------------------------------------------------
class Byte_Mapper_seq_en_held extends uvm_sequence #(Byte_Mapper_sequence_item);
  `uvm_object_utils(Byte_Mapper_seq_en_held)
  `uvm_declare_p_sequencer(Byte_Mapper_sequencer)

  Byte_Mapper_sequence_item req;
  int num_txn = 5;
  logic [1:0] cur_width;

  bit [63:0] [7:0] data_corner[] = '{{64{8'h00}}, {64{8'hFF}}, {64{8'hAA}}, {64{8'h55}}, {64{8'h01}}, {64{8'h10}}, 512'b1, {{32{8'h00}}, {32{8'hFF}}}, {{32{8'hFF}}, {32{8'h00}}}, 
                                    {{32{8'h00}}, {32{8'hAA}}}, {{32{8'hAA}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'h55}}}, {{32{8'h55}}, {32{8'h00}}}};

  function new(string name = "Byte_Mapper_seq_en_held");
    super.new(name);
  endfunction

  virtual task body();
    // TODO: implement per V-plan BM-07_TC01 S2
    req = Byte_Mapper_sequence_item::type_id::create("req");

    repeat (num_txn) begin
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch inside {2'b01, 2'b10, 2'b11}; lp_data_Synch inside {data_corner};}) else `uvm_fatal("SEQ", "Randomization failed")
      cur_width = req.width_degrade_LTSM_Synch;
      finish_item(req);
      p_sequencer.seqr_aport.write(req);

      // EN held for more than 65 cycles
      repeat (130) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b1;}) else `uvm_fatal("SEQ", "Randomization failed")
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

`endif // BYTE_MAPPER_SEQ_EN_HELD_SVH
