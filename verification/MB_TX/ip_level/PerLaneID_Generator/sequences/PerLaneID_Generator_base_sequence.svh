// test_0
class PerLaneID_EN_disabled_sequence extends uvm_sequence #(PerLaneID_Generator_sequence_item);
  `uvm_object_utils(PerLaneID_EN_disabled_sequence)
  `uvm_declare_p_sequencer(PerLaneID_Generator_sequencer)

  PerLaneID_Generator_sequence_item seq_item;

  function new(string name = "PerLaneID_EN_disabled_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");
    repeat(10)begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 0;
      seq_item.width_degrade_LTSM_Synch = 0;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
  endtask
endclass
// test_1
class PerLaneID_EN_high_width_00_sequence extends uvm_sequence #(PerLaneID_Generator_sequence_item);
  `uvm_object_utils(PerLaneID_EN_high_width_00_sequence)
  `uvm_declare_p_sequencer(PerLaneID_Generator_sequencer)

  PerLaneID_Generator_sequence_item seq_item;

  function new(string name = "PerLaneID_EN_high_width_00_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");
    repeat(2048)begin
      start_item(seq_item);
      if(!seq_item.randomize() 
          with {seq_item.PerLaneID_EN == 1; 
                seq_item.width_degrade_LTSM_Synch == 0;}
        ) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
  endtask
endclass
// test_2
class PerLaneID_EN_high_width_01_sequence extends uvm_sequence #(PerLaneID_Generator_sequence_item);
  `uvm_object_utils(PerLaneID_EN_high_width_01_sequence)
  `uvm_declare_p_sequencer(PerLaneID_Generator_sequencer)

  PerLaneID_Generator_sequence_item seq_item;

  function new(string name = "PerLaneID_EN_high_width_01_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");
    // start from the idle state
    repeat(10)begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 0; 
      seq_item.width_degrade_LTSM_Synch = 2'b01;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
    repeat(2048)begin
      start_item(seq_item);
      if(!seq_item.randomize() 
          with {seq_item.PerLaneID_EN == 1; 
                seq_item.width_degrade_LTSM_Synch == 1;}
        ) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
  endtask
endclass
// test_3
class PerLaneID_EN_high_width_10_sequence extends uvm_sequence #(PerLaneID_Generator_sequence_item);
  `uvm_object_utils(PerLaneID_EN_high_width_10_sequence)
  `uvm_declare_p_sequencer(PerLaneID_Generator_sequencer)

  PerLaneID_Generator_sequence_item seq_item;

  function new(string name = "PerLaneID_EN_high_width_10_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");
    // start from the idle state
    repeat(10)begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 0; 
      seq_item.width_degrade_LTSM_Synch = 2'b10;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
    repeat(2048)begin
      start_item(seq_item);
      if(!seq_item.randomize() 
          with {seq_item.PerLaneID_EN == 1; 
                seq_item.width_degrade_LTSM_Synch == 2;}
        ) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
  endtask
endclass
// test_4
class PerLaneID_EN_high_width_11_sequence extends uvm_sequence #(PerLaneID_Generator_sequence_item);
  `uvm_object_utils(PerLaneID_EN_high_width_11_sequence)
  `uvm_declare_p_sequencer(PerLaneID_Generator_sequencer)

  PerLaneID_Generator_sequence_item seq_item;

  function new(string name = "PerLaneID_EN_high_width_11_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");
    // start from the idle state
    repeat(10)begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 0; 
      seq_item.width_degrade_LTSM_Synch = 2'b11;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
    repeat(2048)begin
      start_item(seq_item);
      if(!seq_item.randomize() 
          with {seq_item.PerLaneID_EN == 1; 
                seq_item.width_degrade_LTSM_Synch == 3;}
        ) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
  endtask
endclass

// test_5
class early_abort_mid_burst_sequence extends uvm_sequence #(PerLaneID_Generator_sequence_item);
  `uvm_object_utils(early_abort_mid_burst_sequence)
  `uvm_declare_p_sequencer(PerLaneID_Generator_sequencer)

  PerLaneID_Generator_sequence_item seq_item;

  function new(string name = "early_abort_mid_burst_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");
    // start from the idle state
    repeat(10)begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 0; 
      seq_item.width_degrade_LTSM_Synch = 2'b11;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
    // start a new pattern
    repeat(1024)begin
      start_item(seq_item);
        seq_item.PerLaneID_EN = 1; 
        seq_item.width_degrade_LTSM_Synch = 3;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
    /* reset the pattern at the middle to ensure that all outputs and counters 
       will return to the initial state*/
    repeat(10)begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 0;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
    // regenerate the pattern again
    repeat(2048)begin
      start_item(seq_item);
        seq_item.PerLaneID_EN = 1;
        seq_item.width_degrade_LTSM_Synch = 3;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
  endtask
endclass


// test_6
class constrained_random_ltsm_training_sequence extends uvm_sequence #(PerLaneID_Generator_sequence_item);
  `uvm_object_utils(constrained_random_ltsm_training_sequence)
  `uvm_declare_p_sequencer(PerLaneID_Generator_sequencer)

  PerLaneID_Generator_sequence_item seq_item;

  function new(string name = "constrained_random_ltsm_training_sequence");
    super.new(name);
  endfunction

  task body();

    seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");

    // start from the idle state
    repeat(10)begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 0; 
      seq_item.width_degrade_LTSM_Synch = 0;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
    repeat (50) begin
      // full 2,048 UI + 10 post-Done_3 hold cycles
      if(!seq_item.randomize() 
          with {seq_item.width_degrade_LTSM_Synch inside {2'b01, 2'b10, 2'b11};} // only valid lanes
        ) `uvm_error("SEQ", "Randomization failed")

      repeat (2058) begin
        start_item(seq_item);
        seq_item.PerLaneID_EN = 1'b1;
        finish_item(seq_item);
        p_sequencer.seqr_aport.write(seq_item);
      end
      // 5 cycles gap
      repeat (5) begin
        start_item(seq_item);
        seq_item.PerLaneID_EN = 1'b0;
        finish_item(seq_item);
        p_sequencer.seqr_aport.write(seq_item);
      end
    end
  endtask
endclass

// test_7
class repeated_enable_disable_stress_sequence extends uvm_sequence #(PerLaneID_Generator_sequence_item);
  `uvm_object_utils(repeated_enable_disable_stress_sequence)
  `uvm_declare_p_sequencer(PerLaneID_Generator_sequencer)

  PerLaneID_Generator_sequence_item seq_item;

  function new(string name = "repeated_enable_disable_stress_sequence");
    super.new(name);
  endfunction

  task body();

    seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");

    // start from the idle state
    repeat(5)begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 0; 
      seq_item.width_degrade_LTSM_Synch = 0;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end

    repeat(50)begin

      // Randomize width for each new operation
      if(!seq_item.randomize() with {
        width_degrade_LTSM_Synch inside {2'b01, 2'b10, 2'b11};}
        )`uvm_error("SEQ", "Randomization failed")

      // Enable PerLaneID_Generator for 2048 cycles
      repeat (2048) begin
        start_item(seq_item);
        seq_item.PerLaneID_EN = 1;
        finish_item(seq_item);
        p_sequencer.seqr_aport.write(seq_item);
      end

      // Disable PerLaneID_Generator for exactly 1 cycle
      start_item(seq_item);
      seq_item.PerLaneID_EN = 0;
      seq_item.width_degrade_LTSM_Synch = 0;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);

    end

  endtask

endclass

// test_8
class width_change_during_training_sequence extends uvm_sequence #(PerLaneID_Generator_sequence_item);
  `uvm_object_utils(width_change_during_training_sequence)
  `uvm_declare_p_sequencer(PerLaneID_Generator_sequencer)

  PerLaneID_Generator_sequence_item seq_item;

  function new(string name = "width_change_during_training_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");

    // Register full width while the generator is disabled.
    repeat (2) begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 1'b0;
      seq_item.width_degrade_LTSM_Synch = 2'b11;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end

    // Start training on all 16 lanes.
    repeat (1024) begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 1'b1;
      seq_item.width_degrade_LTSM_Synch = 2'b11;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end

    // Change to lower x8 during the first byte. All 16 lanes should stay active.
    repeat (1024) begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 1'b1;
      seq_item.width_degrade_LTSM_Synch = 2'b01;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end

    // End training and allow the scoreboard to check the final byte.
    repeat (2) begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 1'b0;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end

    // Change to lower x8 during the first byte. All 16 lanes should stay active.
    repeat (2060) begin
      start_item(seq_item);
      seq_item.PerLaneID_EN = 1'b1;
      seq_item.width_degrade_LTSM_Synch = 2'b01;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
    end
  endtask
endclass
