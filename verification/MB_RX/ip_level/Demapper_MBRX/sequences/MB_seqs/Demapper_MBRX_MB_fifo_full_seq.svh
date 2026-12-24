`ifndef DEMAPPER_MBRX_MB_FIFO_FULL_SEQ_SVH
`define DEMAPPER_MBRX_MB_FIFO_FULL_SEQ_SVH

// NEGATIVE / protocol-stress corner case: withhold the result for
// several chunks so the FIFO (16 words = 4 chunks of x16) fills up.
// Writes beyond that point are expected to be dropped silently
// (no overflow indication in the current RTL -- see o_full assertion).
class Demapper_MBRX_MB_fifo_full_seq extends Demapper_MBRX_MB_base_seq;
  `uvm_object_utils(Demapper_MBRX_MB_fifo_full_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_MB_sequencer)

  function new(string name = "Demapper_MBRX_MB_fifo_full_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Start Demapper fifo-full seq (protocol violation)", UVM_LOW)
    // idle(.n(4));

    apply_width_update(3'b011, _MBTRAIN_REPAIR);

    drive_mb_item(.width_degrade(3'b011), .valid_detected(1), .ltsm_state(_ACTIVE));

    // 6 chunks x 4 words = 24 words withheld > 16-entry FIFO
    repeat (16) begin
      drive_mb_item(.width_degrade(3'b011), .deser_done(1), .ltsm_state(_ACTIVE));
    end
    idle(.n(4));

    // drain: send the withheld results back-to-back
    repeat (4) begin
      send_result(0);
      idle(.n(8));
    end
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_FIFO_FULL_SEQ_SVH