`ifndef BYTE_MAPPER_SEQ_WIDTH00_OUTPUTS_SVH
`define BYTE_MAPPER_SEQ_WIDTH00_OUTPUTS_SVH

// -----------------------------------------------------------------------------
// Sequence: Byte_Mapper_seq_width00_outputs
// V-plan BM-02_TC01 S1 (disabled_lanes_test):
//   EN = 1, width = 00, data = X then random / all 0 / all 1 patterns, 1-130 cycles.
//   Expected: all outputs are 0 in every cycle, no Done_2 (C-4).
// -----------------------------------------------------------------------------
class Byte_Mapper_seq_width00_outputs extends uvm_sequence #(Byte_Mapper_sequence_item);
  `uvm_object_utils(Byte_Mapper_seq_width00_outputs)
  `uvm_declare_p_sequencer(Byte_Mapper_sequencer)

  Byte_Mapper_sequence_item req;
  int num_txn = 5;

  bit [63:0] [7:0] data_corner[] = '{{64{8'h00}}, {64{8'hFF}}, {64{8'hAA}}, {64{8'h55}}, {64{8'h01}}, {64{8'h10}}, 512'b1, {{32{8'h00}}, {32{8'hFF}}}, {{32{8'hFF}}, {32{8'h00}}}, 
                                    {{32{8'h00}}, {32{8'hAA}}}, {{32{8'hAA}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'h55}}}, {{32{8'h55}}, {32{8'h00}}}};

  bit [63:0] [7:0] data_invalid[] = '{ {{32{8'hXX}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'hXX}}}, {{32{8'h00}}, {32{8'hAX}}}, {{32{8'hXA}}, {32{8'h00}}}, {{32{8'hX0}}, {32{8'h5X}}}, {{32{8'h5X}}, {32{8'hX0}}}};

  rand bit select_array;

  function new(string name = "Byte_Mapper_seq_width00_outputs");
    super.new(name);
  endfunction

  virtual task body();
    // TODO: implement per V-plan BM-02_TC01 S1
    req = Byte_Mapper_sequence_item::type_id::create("req");

    repeat (2) begin
      start_item(req);
      assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == 2'b00;}) else `uvm_fatal("SEQ", "Randomization failed")
      finish_item(req);
      p_sequencer.seqr_aport.write(req);
    end

    repeat (num_txn) begin
      assert (this.randomize() with {select_array dist {1:=60, 0:=40};})
      else `uvm_fatal("SEQ", "Randomization failed")

      repeat ($urandom_range (1, 130)) begin
        start_item(req);
        assert (req.randomize() with {
        BYTE_MAP_EN == 1'b1; 
        width_degrade_LTSM_Synch == 2'b00;

        if (select_array) {
          lp_data_Synch inside {data_corner};
        }
        else {
          lp_data_Synch inside {data_invalid};
        }

        }) else `uvm_fatal("SEQ", "Randomization failed")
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

`endif // BYTE_MAPPER_SEQ_WIDTH00_OUTPUTS_SVH
