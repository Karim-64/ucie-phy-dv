`ifndef TOGGLE_SYNCHRONIZER_VIRTUAL_SEQUENCE_SVH
`define TOGGLE_SYNCHRONIZER_VIRTUAL_SEQUENCE_SVH

class toggle_synchronizer_virtual_sequence extends uvm_sequence;
  `uvm_object_utils(toggle_synchronizer_virtual_sequence)
  `uvm_declare_p_sequencer(toggle_synchronizer_virtual_sequencer)

  toggle_synchronizer_slow_rst_sequence  slow_rst_seq;
  toggle_synchronizer_fast_rst_sequence  fast_rst_seq;
  toggle_synchronizer_slow_base_sequence slow_seq;
  toggle_synchronizer_fast_base_sequence fast_seq;

  int unsigned num_resets = 50;
  time slow_period = 10ns;

  function new(string name = "toggle_synchronizer_virtual_sequence");
    super.new(name);
  endfunction

  task do_reset();
    slow_rst_seq = toggle_synchronizer_slow_rst_sequence::type_id::create("slow_rst_seq");
    fast_rst_seq = toggle_synchronizer_fast_rst_sequence::type_id::create("fast_rst_seq");
    fork
      slow_rst_seq.start(p_sequencer.slow_seqr);
      fast_rst_seq.start(p_sequencer.fast_seqr);
    join
  endtask

  task do_traffic();
  slow_seq = toggle_synchronizer_slow_base_sequence::type_id::create("slow_seq");
  fast_seq = toggle_synchronizer_fast_base_sequence::type_id::create("fast_seq");

  fork
    slow_seq.start(p_sequencer.slow_seqr);
    fast_seq.start(p_sequencer.fast_seqr);
    begin
      #(($urandom_range(20, 120)) * slow_period);
      slow_seq.stop = 1;
      fast_seq.stop = 1;
    end
  join
endtask

  task body();
    do_reset();

    repeat (num_resets) begin
      do_traffic();
      do_reset();
    end

    do_traffic();
  endtask
endclass

`endif // TOGGLE_SYNCHRONIZER_VIRTUAL_SEQUENCE_SVH
