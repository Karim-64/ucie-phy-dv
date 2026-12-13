`ifndef BYTE_MAPPER_SEQ_CHUNK_CONTROL_SIGNALS_SVH
`define BYTE_MAPPER_SEQ_CHUNK_CONTROL_SIGNALS_SVH

// -----------------------------------------------------------------------------
// Sequence: Byte_Mapper_seq_chunk_control_signals
// V-plan BM-05_TC01 S1 [Corner] (control_signals_test):
//   each width, random chunk data, EN rises at a random cycle. Expected:
//   - all outputs are 0 before EN (C-3); the first output comes one clock after EN
//     and outputs change every 8 cycles;
//   - Valid = 0x0F, VLD_SER_EN = 1 and LANE_SER_EN = 1 for the whole chunk, with
//     no gap;
//   - Done_2 = 1 only in the last phase (8 cycles), once per chunk;
//   - the chunk lasts 32 cycles (width 11) or 64 cycles (01 / 10); after it the
//     outputs return to 0 and the chunk is not re-sent while EN stays high
//     (C-1, RTL: idle; LANE_SER_EN logged for C-2).
// -----------------------------------------------------------------------------
class Byte_Mapper_seq_chunk_control_signals extends uvm_sequence #(Byte_Mapper_sequence_item);
  `uvm_object_utils(Byte_Mapper_seq_chunk_control_signals)
  `uvm_declare_p_sequencer(Byte_Mapper_sequencer)

  Byte_Mapper_sequence_item req;
  int num_txn = 5;
  bit [1:0] cur_width;

  bit [63:0] [7:0] data_corner[] = '{{64{8'h00}}, {64{8'hFF}}, {64{8'hAA}}, {64{8'h55}}, {64{8'h01}}, {64{8'h10}}, 512'b1, {{32{8'h00}}, {32{8'hFF}}}, {{32{8'hFF}}, {32{8'h00}}}, 
                                    {{32{8'h00}}, {32{8'hAA}}}, {{32{8'hAA}}, {32{8'h00}}}, {{32{8'h00}}, {32{8'h55}}}, {{32{8'h55}}, {32{8'h00}}}};

  rand bit select_array;

  function new(string name = "Byte_Mapper_seq_chunk_control_signals");
    super.new(name);
  endfunction

  virtual task body();
    // TODO: implement per V-plan BM-05_TC01 S1
    req = Byte_Mapper_sequence_item::type_id::create("req");

    repeat (num_txn) begin
      // EN low for a random 1-70 cycles: EN rises at a random cycle
      repeat ($urandom_range (1, 70)) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b0;}) else `uvm_fatal("SEQ", "Randomization failed")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end

      // choose the width and the chunk data while EN = 0
      assert (this.randomize() with {select_array dist {1:=90, 0:=10};})
      else `uvm_fatal("SEQ", "Randomization failed")

      start_item(req);
      assert (req.randomize() with {
      BYTE_MAP_EN == 1'b0;
      width_degrade_LTSM_Synch inside {2'b01, 2'b10, 2'b11};

      if (select_array) {
        lp_data_Synch inside {data_corner};
      }

      }) else `uvm_fatal("SEQ", "Randomization failed")
      cur_width = req.width_degrade_LTSM_Synch;
      finish_item(req);
      p_sequencer.seqr_aport.write(req);

      // raise EN and hold it for the whole chunk (width stable while EN = 1)
      repeat (cur_width == 2'b11 ? 33 : 65) begin
        start_item(req);
        assert (req.randomize() with {BYTE_MAP_EN == 1'b1; width_degrade_LTSM_Synch == cur_width;}) else `uvm_fatal("SEQ", "Randomization failed")
        finish_item(req);
        p_sequencer.seqr_aport.write(req);
      end

      // drop EN after the chunk and keep the gap low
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
    end

  endtask
endclass

`endif // BYTE_MAPPER_SEQ_CHUNK_CONTROL_SIGNALS_SVH
