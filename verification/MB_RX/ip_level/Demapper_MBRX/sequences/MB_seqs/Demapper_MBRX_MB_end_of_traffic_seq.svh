`ifndef DEMAPPER_MBRX_MB_END_OF_TRAFFIC_SEQ_SVH
`define DEMAPPER_MBRX_MB_END_OF_TRAFFIC_SEQ_SVH

// Corner case: MB_RX_Done vs. where Valid_Detected lands relative to
// the Timer's alarm. vd_offset = -1 means no new chunk starts at all.
class Demapper_MBRX_MB_end_of_traffic_seq extends Demapper_MBRX_MB_base_seq;
  `uvm_object_utils(Demapper_MBRX_MB_end_of_traffic_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_MB_sequencer)

  function new(string name = "Demapper_MBRX_MB_end_of_traffic_seq");
    super.new(name);
  endfunction

  protected task run_one(int off);
    send_chunk(.w(3'b011), .chunk_gap(0));
    for (int k = 1; k <= 12; k++)
      drive_mb_item(.valid_detected(k == off), .ltsm_state(_ACTIVE));
    idle(.n(10), .st(_ACTIVE));
  endtask

  virtual task body();
    `uvm_info(get_type_name(), "Start Demapper end-of-traffic seq", UVM_LOW)
    run_one(-1);
    for (int i = 0; i <= 6; i++) run_one(i);
    run_one(-1);
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_END_OF_TRAFFIC_SEQ_SVH