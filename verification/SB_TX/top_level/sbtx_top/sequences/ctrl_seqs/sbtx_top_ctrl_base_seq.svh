`ifndef SBTX_TOP_CTRL_BASE_SEQ_SVH
`define SBTX_TOP_CTRL_BASE_SEQ_SVH

class sbtx_top_ctrl_base_seq extends uvm_sequence#(sbtx_top_ctrl_sequence_item);
  `uvm_object_utils(sbtx_top_ctrl_base_seq)
  `uvm_declare_p_sequencer(sbtx_top_ctrl_sequencer)

  function new(string name = "sbtx_top_ctrl_base_seq");
    super.new(name);
  endfunction

  // Helper task to drive a single ctrl cycle and notify the ctrl monitor
  virtual task drive_ctrl_item(logic RST_n = 1'b1, logic [2:0] State = 3'b000, logic Send_Pattern = 1'b0, logic Progress_Stop = 1'b0);
    sbtx_top_ctrl_sequence_item m_item;
    logic _RST_n = RST_n;
    logic [2:0] _State = State;
    logic _Send_Pattern = Send_Pattern;
    logic _Progress_Stop = Progress_Stop;

    m_item = sbtx_top_ctrl_sequence_item::type_id::create("m_item");
    start_item(m_item);
    if (!m_item.randomize() with {
      m_item.RST_n == _RST_n;
      m_item.State == _State;
      m_item.Send_Pattern == _Send_Pattern;
      m_item.Progress_Stop == _Progress_Stop;
    }) `uvm_fatal("CTRL_BASE_SEQ", "Randomization failed for ctrl m_item")
    p_sequencer.seqr_aport.write(m_item);
    finish_item(m_item);
  endtask

  // Helper task to drive N idle cycles on the ctrl interface
  virtual task drive_ctrl_idle(int cycles = 1);
    repeat (cycles) begin
      drive_ctrl_item();
    end
  endtask

  virtual task body();
    drive_ctrl_idle(1);
  endtask
endclass

`endif // SBTX_TOP_CTRL_BASE_SEQ_SVH
