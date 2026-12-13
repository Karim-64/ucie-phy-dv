`ifndef TOGGLE_SYNCHRONIZER_FAST_RST_SEQUENCE_SVH
`define TOGGLE_SYNCHRONIZER_FAST_RST_SEQUENCE_SVH

class toggle_synchronizer_fast_rst_sequence extends uvm_sequence #(toggle_synchronizer_fast_sequence_item);
  `uvm_object_utils(toggle_synchronizer_fast_rst_sequence)
  `uvm_declare_p_sequencer(toggle_synchronizer_fast_sequencer)

  toggle_synchronizer_fast_sequence_item seq_item;

  function new(string name = "toggle_synchronizer_fast_rst_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = toggle_synchronizer_fast_sequence_item::type_id::create("seq_item");
    start_item(seq_item);
    seq_item.f_rst_n = 1'b0;
    seq_item.event_in = 1'b0;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
  endtask
endclass

`endif // TOGGLE_SYNCHRONIZER_FAST_RST_SEQUENCE_SVH
