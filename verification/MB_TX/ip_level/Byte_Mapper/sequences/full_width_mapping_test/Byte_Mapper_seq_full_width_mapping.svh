`ifndef BYTE_MAPPER_SEQ_FULL_WIDTH_MAPPING_SVH
`define BYTE_MAPPER_SEQ_FULL_WIDTH_MAPPING_SVH

// -----------------------------------------------------------------------------
// Sequence: Byte_Mapper_seq_full_width_mapping
// V-plan BM-03_TC01 S1 (full_width_mapping_test):
//   EN = 1, width 11, data = byte i = i, 255 - i, walking-1/0, 0x55.., all 0/1
//   and one random chunk, 65 cycles each. Expected: 4 phases of 16 bytes; lane k
//   carries bytes k, 16 + k, 32 + k, 48 + k (Byte 0 to Lane 0).
// -----------------------------------------------------------------------------
class Byte_Mapper_seq_full_width_mapping extends uvm_sequence #(Byte_Mapper_sequence_item);
  `uvm_object_utils(Byte_Mapper_seq_full_width_mapping)
  `uvm_declare_p_sequencer(Byte_Mapper_sequencer)

  Byte_Mapper_sequence_item req;
  int num_txn = 50;
  bit [7:0] prev_data = 1;

  bit [63:0] [7:0] data_corner[] = '{{64{8'h00}}, {64{8'hFF}}, {64{8'hAA}}, {64{8'h55}}, {64{8'h01}}, {64{8'h10}}, 512'b1, {{32{8'h00}}, {32{8'hFF}}}, {{32{8'hFF}}, {32{8'h00}}}, 
                                    {{32{8'h00}}, {32{8'hAA}}}, {{32{8'hAA}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'h55}}}, {{32{8'h55}}, {32{8'h00}}}};

  bit [63:0] [7:0] data_invalid[] = '{ {{32{8'hXX}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'hXX}}}, {{32{8'h00}}, {32{8'hAX}}}, {{32{8'hXA}}, {32{8'h00}}}, {{32{8'hX0}}, {32{8'h5X}}}, {{32{8'h5X}}, {32{8'hX0}}}};

  rand bit select_array;

  function new(string name = "Byte_Mapper_seq_full_width_mapping");
    super.new(name);
  endfunction

  virtual task body();
    // TODO: implement per V-plan BM-03_TC01 S1

    req = Byte_Mapper_sequence_item::type_id::create("req");
    repeat (2) begin
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    // ------------------------------------------------------------------
    // Directed full-width chunk: each 16-byte phase has bytes 0-7 = 0x00
    // and bytes 8-15 = 0xFF.  Phase k therefore drives lanes 0-7 low and
    // lanes 8-15 used, which covers the cross bin <full, zero, used>.
    // ------------------------------------------------------------------
    start_item(req);
    req.BYTE_MAP_EN                = 1'b1;
    req.width_degrade_LTSM_Synch   = 2'b11;
    for (int g = 0; g < 4; g++)
      for (int b = 0; b < 16; b++)
        req.lp_data_Synch[g*16 + b] = (b < 8) ? 8'h00 : 8'hFF;
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
    repeat (32) begin
      start_item(req);
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    start_item(req);
    req.BYTE_MAP_EN = 1'b0;
    finish_item(req);
    p_sequencer.seqr_aport.write(req);

    repeat (num_txn) begin

      assert (this.randomize() with {select_array dist {1:=90, 0:=10};})
      else `uvm_fatal("SEQ", "Randomization failed")

      assert (req.randomize() with {
      BYTE_MAP_EN == 1'b1; 
      width_degrade_LTSM_Synch == 2'b11;
      
      if (select_array) {
        lp_data_Synch inside {data_corner};
      }        
      else {
        lp_data_Synch inside {data_invalid};
      }

      }) else `uvm_fatal("SEQ", "Randomization failed")
      repeat (33) begin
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

`endif // BYTE_MAPPER_SEQ_FULL_WIDTH_MAPPING_SVH
