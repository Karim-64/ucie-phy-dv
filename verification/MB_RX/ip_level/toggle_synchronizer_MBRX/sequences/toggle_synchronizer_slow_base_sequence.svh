`ifndef TOGGLE_SYNCHRONIZER_SLOW_BASE_SEQUENCE_SVH
`define TOGGLE_SYNCHRONIZER_SLOW_BASE_SEQUENCE_SVH

class toggle_synchronizer_slow_base_sequence extends uvm_sequence #(toggle_synchronizer_slow_sequence_item);
  `uvm_object_utils(toggle_synchronizer_slow_base_sequence)
  `uvm_declare_p_sequencer(toggle_synchronizer_slow_sequencer)

  toggle_synchronizer_slow_sequence_item seq_item;

  bit stop = 0;

  function new(string name = "toggle_synchronizer_slow_base_sequence");
    super.new(name);
  endfunction

  task body();
    repeat(150) begin
      if (stop) break;
      seq_item = toggle_synchronizer_slow_sequence_item::type_id::create("seq_item");
      start_item(seq_item);
      assert(seq_item.randomize() with { s_rst_n == 1; });
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
  endtask
endclass

`endif // TOGGLE_SYNCHRONIZER_SLOW_BASE_SEQUENCE_SVH
