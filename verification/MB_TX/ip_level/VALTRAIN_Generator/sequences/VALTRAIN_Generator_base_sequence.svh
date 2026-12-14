class VALTRAIN_Generator_reset_sequence extends uvm_sequence #(VALTRAIN_Generator_sequence_item);
  `uvm_object_utils(VALTRAIN_Generator_reset_sequence)
  `uvm_declare_p_sequencer(VALTRAIN_Generator_sequencer)

  VALTRAIN_Generator_sequence_item seq_item;

  function new(string name = "VALTRAIN_Generator_reset_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = VALTRAIN_Generator_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0); // disbale constraints
    repeat(5)begin
      start_item(seq_item);
      if (!seq_item.randomize() with {seq_item.VALTRAIN_EN == 1'b0;} ) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end

  endtask
endclass


class VALTRAIN_Generator_active_sequence extends uvm_sequence #(VALTRAIN_Generator_sequence_item);
  `uvm_object_utils(VALTRAIN_Generator_active_sequence)
  `uvm_declare_p_sequencer(VALTRAIN_Generator_sequencer)

  VALTRAIN_Generator_sequence_item seq_item;

  function new(string name = "VALTRAIN_Generator_active_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = VALTRAIN_Generator_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(1); // enable constraints
    // generate 1024 UI (8*128) and make the validtrain_en high all for all 1024 UI
    repeat(100) begin
    for(int i=0;i<1025;i++)begin  
      start_item(seq_item);
      seq_item.counter = i;
      if (!seq_item.randomize()) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item); 
    end
    end
  endtask

endclass

class VALTRAIN_Generator_more_than_128_iterations_sequence extends uvm_sequence #(VALTRAIN_Generator_sequence_item);
  `uvm_object_utils(VALTRAIN_Generator_more_than_128_iterations_sequence)
  `uvm_declare_p_sequencer(VALTRAIN_Generator_sequencer)

  VALTRAIN_Generator_sequence_item seq_item;

  function new(string name = "VALTRAIN_Generator_more_than_128_iterations_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = VALTRAIN_Generator_sequence_item::type_id::create("seq_item");

    // test what happen if enable is high for more than 128 iterations
    seq_item.constraint_mode(0); // disable constraints

    repeat(2000) begin
      start_item(seq_item);
      if (!seq_item.randomize() with {seq_item.VALTRAIN_EN == 1'b1;})`uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
  endtask

endclass

class VALTRAIN_Generator_interruption_sequence extends uvm_sequence #(VALTRAIN_Generator_sequence_item);

  `uvm_object_utils(VALTRAIN_Generator_interruption_sequence)
  `uvm_declare_p_sequencer(VALTRAIN_Generator_sequencer)

  VALTRAIN_Generator_sequence_item seq_item;

  function new(string name = "VALTRAIN_Generator_interruption_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = VALTRAIN_Generator_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0); // disable constraints

    // Enable training for 100 cycles
    repeat (512) begin
      start_item(seq_item);
      if (!seq_item.randomize() with {VALTRAIN_EN == 1'b1;}) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end

    // Disable training to reset the internal counters
    repeat (5) begin
      start_item(seq_item);
      if (!seq_item.randomize() with {VALTRAIN_EN == 1'b0;})`uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end

    // Re-enable training and check that it starts again
    repeat (1024) begin
      start_item(seq_item);
      if (!seq_item.randomize() with {VALTRAIN_EN == 1'b1;}) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
  endtask
endclass

