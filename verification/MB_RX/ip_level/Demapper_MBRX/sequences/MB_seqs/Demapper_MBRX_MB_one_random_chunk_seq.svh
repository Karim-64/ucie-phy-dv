`ifndef DEMAPPER_MBRX_MB_ONE_RANDOM_CHUNK_SEQ_SVH
`define DEMAPPER_MBRX_MB_ONE_RANDOM_CHUNK_SEQ_SVH

class Demapper_MBRX_MB_one_random_chunk_seq extends Demapper_MBRX_MB_base_seq;
  `uvm_object_utils(Demapper_MBRX_MB_one_random_chunk_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_MB_sequencer)

  rand logic [WIDTH_DEGRADE_LENGTH-1:0] width;
  logic [WIDTH_DEGRADE_LENGTH-1:0] width_taken = 3'b011;
  rand bit          is_err;
  rand int unsigned chunk_gap;
  rand bit          change_width;

  constraint c_width  { width inside {3'b011, 3'b001, 3'b010}; }
  constraint c_gap    { chunk_gap inside {[0:6]}; }
  constraint c_err    { is_err       dist {0 := 80, 1 := 20}; }
  constraint c_change { change_width dist {0 := 70, 1 := 30}; }

  function new(string name = "Demapper_MBRX_MB_one_random_chunk_seq");
    super.new(name);
  endfunction

  virtual task body();
    if (change_width) begin
      apply_width_update(width, _MBTRAIN_REPAIR);
      width_taken = width;
    end
    send_chunk(.w(width_taken), .is_err(is_err), .chunk_gap(chunk_gap));
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_ONE_RANDOM_CHUNK_SEQ_SVH