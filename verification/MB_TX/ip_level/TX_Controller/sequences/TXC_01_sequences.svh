// TXC-01_TC01
class txc_powerup_rst_sequence extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_powerup_rst_sequence)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;

  function new(string name = "txc_powerup_rst_sequence");
    super.new(name);
  endfunction

  task body();
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    mon_item = TX_Controller_mon_sequence_item::type_id::create("mon_item");
    seq_item.constraint_mode(0);

    // reset for 10 cycles
    repeat (10) begin
      start_item(seq_item);
      if (!seq_item.randomize() with {
        seq_item.RST_n == 0;
        seq_item.Opcode_Synch == 5'b00000;
        seq_item.Start_LTSM_Synch == 0;
        seq_item.EMPTY == 1;
        seq_item.EMPTY_2 == 1;
        seq_item.width_degrade_LTSM_Synch == 2'b00;
      }) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
      p_sequencer.mon_analysis_fifo.get(mon_item);
    end

    // Release reset with idle opcode
    repeat (5) begin
      start_item(seq_item);
      if (!seq_item.randomize() with {
        seq_item.RST_n == 1;
        seq_item.Opcode_Synch == 5'b00000;
        seq_item.Start_LTSM_Synch == 0;
        seq_item.EMPTY == 1;
        seq_item.EMPTY_2 == 1;
        seq_item.width_degrade_LTSM_Synch == 2'b00;
      }) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
      p_sequencer.mon_analysis_fifo.get(mon_item);
    end

    // reset pulse of 1 clock
    repeat (1) begin
      start_item(seq_item);
      if (!seq_item.randomize() with {
        seq_item.RST_n == 0;
        seq_item.Opcode_Synch == 5'b00000;
        seq_item.Start_LTSM_Synch == 0;
        seq_item.EMPTY == 1;
        seq_item.EMPTY_2 == 1;
        seq_item.width_degrade_LTSM_Synch == 2'b00;
      })
        `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
      p_sequencer.mon_analysis_fifo.get(mon_item);
    end

    // release reset on idle state 
    repeat (5) begin
      start_item(seq_item);
      if (!seq_item.randomize() with {
        seq_item.RST_n == 1;
        seq_item.Opcode_Synch == 5'b00000;
        seq_item.Start_LTSM_Synch == 0;
        seq_item.EMPTY == 1;
        seq_item.EMPTY_2 == 1;
        seq_item.width_degrade_LTSM_Synch == 2'b00;
      }) `uvm_error("SEQ", "Randomization failed")
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
      p_sequencer.mon_analysis_fifo.get(mon_item);
    end
  endtask
endclass


// TXC-01_TC02
class txc_valtrain_idle_interruption_sequence extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_valtrain_idle_interruption_sequence)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item    mon_item;

  function new(string name = "txc_valtrain_idle_interruption_sequence");
    super.new(name);
  endfunction

  task drive_cycle(input logic [4:0] opcode, input logic start);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = start;
    seq_item.RST_n                    = 1'b1;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    seq_item.width_degrade_LTSM_Synch = 2'b00;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask


  task wait_for_done_1();
    // keep VALTRAIN active while waiting for the actual Done_1 signal
    while (mon_item.Done_1 !== 1'b1)
      drive_cycle(5'b00101, 1'b0);
  endtask


  task body();
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);
    // start from idle state 
    repeat (2)
      drive_cycle(5'b00000, 1'b0);

    // Start VALTRAIN with a one-cycle Start pulse.
    drive_cycle(5'b00101, 1'b1);
    // Continue VALTRAIN until the selected interruption point.
    repeat (512)
      drive_cycle(5'b00101, 1'b0);
    // interrupt VALTRAIN by applying IDLE
    repeat (2)
      drive_cycle(5'b00000, 1'b0);
    // restart VALTRAIN with a one-cycle Start pulse
    drive_cycle(5'b00101, 1'b1);
    // wait for the actual BFM completion
    wait_for_done_1();
    // retrn to IDLE
    repeat (2)
      drive_cycle(5'b00000, 1'b0);
  endtask

endclass

// TXC-01_TC03
class txc_perlaneid_idle_interruption_sequence extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_perlaneid_idle_interruption_sequence)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;
  function new(string name = "txc_perlaneid_idle_interruption_sequence");
    super.new(name);
  endfunction

  task drive_cycle(input logic [4:0] opcode, input logic start);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = start;
    seq_item.RST_n                    = 1'b1;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    seq_item.width_degrade_LTSM_Synch = 2'b11;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask


  task body();
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);

    // Start PerLaneID
    drive_cycle(5'b00110, 1'b1);
    // Continue PerLaneID
    repeat (1024)
      drive_cycle(5'b00110, 1'b0);
    // IDLE does not interrupt an active PerLaneID operation; wait for its BFM completion.
    repeat (5)
      drive_cycle(5'b00000, 1'b0);
    while (mon_item.Done_3 !== 1'b1)
      drive_cycle(5'b00110, 1'b0);
    repeat (2)
      drive_cycle(5'b00000, 1'b0);

    // Restart PerLaneID
    drive_cycle(5'b00110, 1'b1);
    while (mon_item.Done_3 !== 1'b1)
      drive_cycle(5'b00110, 1'b0);
    repeat (2)
      drive_cycle(5'b00000, 1'b0);
  endtask

endclass


// TXC-01_TC04
class txc_lfsr_idle_interruption_sequence extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_lfsr_idle_interruption_sequence)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;
  function new(string name = "txc_lfsr_idle_interruption_sequence");
    super.new(name);
  endfunction

  task drive_cycle(input logic [4:0] opcode, input logic start);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = start;
    seq_item.RST_n                    = 1'b1;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    seq_item.width_degrade_LTSM_Synch = 2'b11;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);
    // Start LFSR
    drive_cycle(5'b01001, 1'b1);
    // Continue LFSR
    repeat (2048)
      drive_cycle(5'b01001, 1'b0);
    // IDLE does not interrupt LFSR; wait for its internal End_LTSM completion.
    repeat (5)
      drive_cycle(5'b00000, 1'b0);
    while (mon_item.End_LTSM !== 1'b1)
      drive_cycle(5'b01001, 1'b0);
    repeat (2)
      drive_cycle(5'b00000, 1'b0);

    // Restart LFSR
    drive_cycle(5'b01001, 1'b1);
    while (mon_item.End_LTSM !== 1'b1)
      drive_cycle(5'b01001, 1'b0);
    repeat (2)
      drive_cycle(5'b00000, 1'b0);
  endtask

endclass


// TXC-01_TC05
class txc_all_idle_opcodes_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);

  `uvm_object_utils(txc_all_idle_opcodes_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item    mon_item;
  function new(string name = "txc_all_idle_opcodes_seq");
    super.new(name);
  endfunction

  // Drive one cycle
  task drive_cycle(input logic [4:0] opcode);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.RST_n                    = 1'b1;
    seq_item.Start_LTSM_Synch         = 1'b0;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    seq_item.width_degrade_LTSM_Synch = 2'b00;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();
    // register all idle opcodes
    logic [4:0] idle_opcodes [12] = '{
      5'b00000, 5'b00001, 5'b00010, 5'b00011, 5'b00100,
      5'b01010, 5'b01011, 5'b01100,
      5'b10100, 5'b10101, 5'b10111, 5'b11000
    };

    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    mon_item = TX_Controller_mon_sequence_item::type_id::create("mon_item");
    seq_item.constraint_mode(0);

    // reset and enter IDLE
    repeat (2) begin
      start_item(seq_item);
      seq_item.Opcode_Synch             = 5'b00000;
      seq_item.RST_n                    = 1'b0;
      seq_item.Start_LTSM_Synch         = 1'b0;
      seq_item.EMPTY                    = 1'b1;
      seq_item.EMPTY_2                  = 1'b1;
      seq_item.width_degrade_LTSM_Synch = 2'b00;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
      p_sequencer.mon_analysis_fifo.get(mon_item);
    end
    // release reset
    repeat (2)
      drive_cycle(5'b00000);
    // test all idle opcodes for 5 cyles
    foreach (idle_opcodes[i]) begin
      repeat (5) begin
        drive_cycle(idle_opcodes[i]);
      end
    end
  endtask
endclass

// TXC-01_TC06
class txc_reserved_unmapped_opcodes_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);

  `uvm_object_utils(txc_reserved_unmapped_opcodes_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item    mon_item;

  function new(string name = "txc_reserved_unmapped_opcodes_seq");
    super.new(name);
  endfunction


  // Drive one cycle
  task drive_cycle(input logic [4:0] opcode);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.RST_n                    = 1'b1;
    seq_item.Start_LTSM_Synch         = 1'b0;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    seq_item.width_degrade_LTSM_Synch = 2'b00;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();
    // register all unmapped opcodes
    logic [4:0] unmapped_opcodes [7] = '{
      5'b11001, 5'b11010, 5'b11011, 5'b11100,
      5'b11101, 5'b11110, 5'b11111
    };

    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    mon_item = TX_Controller_mon_sequence_item::type_id::create("mon_item");
    seq_item.constraint_mode(0);

    // reset and enter idle 
    repeat (2) begin
      start_item(seq_item);
      seq_item.Opcode_Synch             = 5'b00000;
      seq_item.RST_n                    = 1'b0;
      seq_item.Start_LTSM_Synch         = 1'b0;
      seq_item.EMPTY                    = 1'b1;
      seq_item.EMPTY_2                  = 1'b1;
      seq_item.width_degrade_LTSM_Synch = 2'b00;
      finish_item(seq_item);
      p_sequencer.seqr_aport.write(seq_item);
      p_sequencer.mon_analysis_fifo.get(mon_item);
    end
    // release reset
    repeat (2)
      drive_cycle(5'b00000);
    // test all unmapped opcodes for 5 cycles
    foreach (unmapped_opcodes[i]) begin
      repeat (5) begin
        drive_cycle(unmapped_opcodes[i]);
      end
    end
  endtask
endclass

// TXC-01_TC07
class txc_valtrain_start_gating_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_valtrain_start_gating_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;

  function new(string name = "txc_valtrain_start_gating_seq");
    super.new(name);
  endfunction
  // Drive one cycle and get the monitor sample
  task drive_cycle(input logic [4:0] opcode);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = 1'b0;
    seq_item.RST_n                    = 1'b1;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    seq_item.width_degrade_LTSM_Synch = 2'b00;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();
    // register all valtrain opcodes
    logic [4:0] valtrain_opcodes [4] = '{5'b00101, 5'b01000, 5'b01101, 5'b01110};
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);

    foreach (valtrain_opcodes[i]) begin
      repeat(5)begin
        drive_cycle(valtrain_opcodes[i]);
      end
    end
  endtask
endclass


// TXC-01_TC08
class txc_perlaneid_start_gating_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_perlaneid_start_gating_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;

  function new(string name = "txc_perlaneid_start_gating_seq");
    super.new(name);
  endfunction


  task drive_cycle(input logic [4:0] opcode);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = 1'b0;
    seq_item.RST_n                    = 1'b1;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    seq_item.width_degrade_LTSM_Synch = 2'b00;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();
    // register all perlanid opcodes
    logic [4:0] perlaneid_opcodes [2] = '{5'b00110, 5'b00111};
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);

    foreach (perlaneid_opcodes[i]) begin
      repeat(5)begin
        drive_cycle(perlaneid_opcodes[i]);
      end
    end
  endtask
endclass


// TXC-01_TC09
class txc_lfsr_start_gating_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_lfsr_start_gating_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;

  function new(string name = "txc_lfsr_start_gating_seq");
    super.new(name);
  endfunction

  task drive_cycle(input logic [4:0] opcode);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = 1'b0;
    seq_item.RST_n                    = 1'b1;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    seq_item.width_degrade_LTSM_Synch = 2'b00;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();
    // register all perlanid opcodes
    logic [4:0] lfsr_opcodes [6] = '{5'b01001, 5'b01111, 5'b10000, 5'b10001, 5'b10010, 5'b10011};
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);

    foreach (lfsr_opcodes[i]) begin
      repeat(5)begin
        drive_cycle(lfsr_opcodes[i]);
      end
    end
  endtask
endclass


// TXC-01_TC10
class txc_active_start_gating_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_active_start_gating_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;

  function new(string name = "txc_active_start_gating_seq");
    super.new(name);
  endfunction

  task drive_cycle(input logic [4:0] opcode);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = 1'b0;
    seq_item.RST_n                    = 1'b1;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    seq_item.width_degrade_LTSM_Synch = 2'b00;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();

    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);
    repeat(5)begin
      drive_cycle(5'b10110);
    end

  endtask
endclass

// TXC-01_TC11
class txc_opcode_decode_matrix_sequence extends uvm_sequence #(TX_Controller_driver_sequence_item);

  `uvm_object_utils(txc_opcode_decode_matrix_sequence)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item    mon_item;

  function new(string name = "txc_opcode_decode_matrix_sequence");
    super.new(name);
  endfunction

  task drive_cycle(
    input logic [4:0] opcode,
    input bit         start_value,
    input logic [1:0] width,
    input bit         empty1,
    input bit         empty2,
    input bit         reset_n
  );

    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = start_value;
    seq_item.width_degrade_LTSM_Synch = width;
    seq_item.EMPTY                    = empty1;
    seq_item.EMPTY_2                  = empty2;
    seq_item.RST_n                    = reset_n;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();

    bit fifo1_empty;
    bit fifo2_empty;
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    mon_item = TX_Controller_mon_sequence_item::type_id::create("mon_item");
    seq_item.constraint_mode(0);

    // 32 opcodes x 2 Start values x 4 widths x 4 FIFO states
    for (int opcode = 0; opcode < 32; opcode++) begin
      for (int start_value = 0; start_value < 2; start_value++) begin
        for (int width = 0; width < 4; width++) begin
          for (int fifo_state = 0; fifo_state < 4; fifo_state++) begin
            fifo1_empty = fifo_state[1];
            fifo2_empty = fifo_state[0];

            // Step 1: Assert active-low reset for one clock
            drive_cycle(5'b00000, 1'b0, width[1:0],fifo1_empty, fifo2_empty, 1'b0);

            // Step 2: Release reset and stay in IDLE for 2 clocks
            repeat (2) begin
              drive_cycle(5'b00000, 1'b0, width[1:0],fifo1_empty, fifo2_empty, 1'b1);
            end

            // Step 3: Apply opcode with one-cycle Start pulse
            drive_cycle(opcode[4:0], start_value[0], width[1:0],fifo1_empty, fifo2_empty, 1'b1);

            // Step 4: Hold opcode for 4 more clocks with Start LOW
            repeat (4) begin
              drive_cycle(opcode[4:0], 1'b0, width[1:0],fifo1_empty, fifo2_empty, 1'b1);
            end
          end
        end
      end
    end
  endtask
endclass


// TXC-01_TC12
class txc_width00_data_gating_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);

  `uvm_object_utils(txc_width00_data_gating_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item    mon_item;

  bit [4:0] test_opcodes[3] = '{5'b00110, 5'b01001, 5'b10110};

  function new(string name = "txc_width00_data_gating_seq");
    super.new(name);
  endfunction

  task drive_cycle(
    input bit [4:0] opcode,
    input bit       start,
    input bit [1:0] width,
    input bit       empty1,
    input bit       empty2
  );
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.RST_n                    = 1'b1;
    seq_item.Start_LTSM_Synch         = start;
    seq_item.width_degrade_LTSM_Synch = width;
    seq_item.EMPTY                    = empty1;
    seq_item.EMPTY_2                  = empty2;
    finish_item(seq_item);

    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task check_gating(input bit [4:0] opcode);
    repeat (5) begin
      // Start = 1, width = 00, both FIFOs non-empty.
      drive_cycle(opcode, 1'b1, 2'b00, 1'b0, 1'b0);
    end
  endtask

  task body();
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);

    // initial reset
    repeat (5)
      drive_cycle(5'b00000, 1'b0, 2'b00, 1'b1, 1'b1);

    foreach (test_opcodes[i]) begin
      check_gating(test_opcodes[i]);
      // return to idle state
      repeat (3)
        drive_cycle(5'b00000, 1'b0, 2'b00, 1'b1, 1'b1);
    end
  endtask

endclass