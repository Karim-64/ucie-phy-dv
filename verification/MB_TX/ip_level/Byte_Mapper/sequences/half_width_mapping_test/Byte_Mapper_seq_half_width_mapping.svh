`ifndef BYTE_MAPPER_SEQ_HALF_WIDTH_MAPPING_SVH
`define BYTE_MAPPER_SEQ_HALF_WIDTH_MAPPING_SVH

// -----------------------------------------------------------------------------
// Sequence: Byte_Mapper_seq_half_width_mapping
// V-plan BM-04_TC01 S1 (half_width_mapping_test):
//   EN = 1, width 01 then 10, data = byte i = i, all 1 and one random chunk, 130
//   cycles each. Expected: 8 phases of 8 bytes; width 01: lane k (0-7) carries bytes
//   8p + k; width 10: lane 8 + k carries bytes 8p + k; the other half is 0 in every cycle.
// -----------------------------------------------------------------------------
class Byte_Mapper_seq_half_width_mapping extends uvm_sequence #(Byte_Mapper_sequence_item);
  `uvm_object_utils(Byte_Mapper_seq_half_width_mapping)
  `uvm_declare_p_sequencer(Byte_Mapper_sequencer)

  Byte_Mapper_sequence_item req;
  int num_txn = 50;

  bit [63:0] [7:0] data_corner[] = '{{64{8'h00}}, {64{8'hFF}}, {64{8'hAA}}, {64{8'h55}}, {64{8'h01}}, {64{8'h10}}, 512'b1, {{32{8'h00}}, {32{8'hFF}}}, {{32{8'hFF}}, {32{8'h00}}}, 
                                    {{32{8'h00}}, {32{8'hAA}}}, {{32{8'hAA}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'h55}}}, {{32{8'h55}}, {32{8'h00}}}};

  rand bit select_array;

  function new(string name = "Byte_Mapper_seq_half_width_mapping");
    super.new(name);
  endfunction

  virtual task body();
    // TODO: implement per V-plan BM-04_TC01 S1
    req = Byte_Mapper_sequence_item::type_id::create("req");

    repeat (2) begin
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    repeat (num_txn) begin
      // width 01 (lower half)
      assert (this.randomize() with {select_array dist {1:=90, 0:=10};})
      else `uvm_fatal("SEQ", "Randomization failed")

      assert (req.randomize() with {
      BYTE_MAP_EN == 1'b1;
      width_degrade_LTSM_Synch == 2'b01;

      if (select_array) {
        lp_data_Synch inside {data_corner};
      }

      }) else `uvm_fatal("SEQ", "Randomization failed")
      repeat (64) begin
        start_item(req);
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end
      
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);

      // width 10 (upper half)
      assert (req.randomize() with {
      BYTE_MAP_EN == 1'b1;
      width_degrade_LTSM_Synch == 2'b10;

      if (select_array) {
        lp_data_Synch inside {data_corner};
      }

      }) else `uvm_fatal("SEQ", "Randomization failed")
      repeat (131) begin
        start_item(req);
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

`endif // BYTE_MAPPER_SEQ_HALF_WIDTH_MAPPING_SVH
