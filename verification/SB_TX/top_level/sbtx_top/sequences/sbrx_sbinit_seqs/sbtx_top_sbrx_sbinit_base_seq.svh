`ifndef SBTX_TOP_SBRX_SBINIT_BASE_SEQ_SVH
`define SBTX_TOP_SBRX_SBINIT_BASE_SEQ_SVH

class sbtx_top_sbrx_sbinit_base_seq extends uvm_sequence#(sbtx_top_sbrx_sbinit_sequence_item);
  `uvm_object_utils(sbtx_top_sbrx_sbinit_base_seq)
  `uvm_declare_p_sequencer(sbtx_top_sbrx_sbinit_sequencer)

  function new(string name = "sbtx_top_sbrx_sbinit_base_seq");
    super.new(name);
  endfunction

  // Helper task to drive a single sbrx_sbinit cycle and notify the sbrx_sbinit monitor
  virtual task drive_sbrx_sbinit_item(logic SB_RST_n = 1'b1, logic Pattern_Detected = 1'b0);
    sbtx_top_sbrx_sbinit_sequence_item m_item;
    logic _SB_RST_n = SB_RST_n;
    logic _Pattern_Detected = Pattern_Detected;

    m_item = sbtx_top_sbrx_sbinit_sequence_item::type_id::create("m_item");
    start_item(m_item);
    if (!m_item.randomize() with {
      m_item.SB_RST_n == _SB_RST_n;
      m_item.Pattern_Detected == _Pattern_Detected;
    }) `uvm_fatal("SBRX_SBINIT_BASE_SEQ", "Randomization failed for sbrx_sbinit m_item")
    p_sequencer.seqr_aport.write(m_item);
    finish_item(m_item);
  endtask

  // Helper task to drive N idle cycles on the sbrx_sbinit interface
  virtual task drive_sbrx_sbinit_idle(int cycles = 1);
    repeat (cycles) begin
      drive_sbrx_sbinit_item();
    end
  endtask

  virtual task body();
    drive_sbrx_sbinit_idle(1);
  endtask
endclass

`endif // SBTX_TOP_SBRX_SBINIT_BASE_SEQ_SVH
