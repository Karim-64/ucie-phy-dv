// TXC-02_TC01
class txc_valtrain_opcodes_exit_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_valtrain_opcodes_exit_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;

  function new(string name = "txc_valtrain_opcodes_exit_seq");
    super.new(name);
  endfunction

  task drive_cycle(logic [4:0] opcode, logic [1:0] width, bit start);
    start_item(seq_item);
    seq_item.Opcode_Synch = opcode;
    seq_item.Start_LTSM_Synch = start;
    seq_item.width_degrade_LTSM_Synch = width;
    seq_item.RST_n = 1'b1;
    seq_item.EMPTY = 1'b1;
    seq_item.EMPTY_2 = 1'b1;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task run_case(logic [4:0] opcode, logic [1:0] width);
    // enter valtrainn state
    drive_cycle(opcode, width, 1'b1);
    // locked at the valtrainn state
    drive_cycle(opcode, width, 1'b0);
    // wait for VALTRAIN BFM completion
    while (mon_item.Done_1 !== 1'b1)
      drive_cycle(opcode, width, 1'b0);
    // return to idle
    repeat (2)
      drive_cycle(5'b00000, width, 1'b0);
  endtask

  task body();
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    mon_item = TX_Controller_mon_sequence_item::type_id::create("mon_item");

    // _MBINIT_REPAIRVAL
    run_case(5'b00101, 2'b00);
    run_case(5'b00101, 2'b01);
    run_case(5'b00101, 2'b10);
    run_case(5'b00101, 2'b11);

    // _MBTRAIN_VALVREF
    run_case(5'b01000, 2'b00);
    run_case(5'b01000, 2'b01);
    run_case(5'b01000, 2'b10);
    run_case(5'b01000, 2'b11);

    // _MBTRAIN_VALTRAINCENTER
    run_case(5'b01101, 2'b00);
    run_case(5'b01101, 2'b01);
    run_case(5'b01101, 2'b10);
    run_case(5'b01101, 2'b11);

    // _MBTRAIN_VALTRAINVREF
    run_case(5'b01110, 2'b00);
    run_case(5'b01110, 2'b01);
    run_case(5'b01110, 2'b10);
    run_case(5'b01110, 2'b11);

  endtask
endclass



// TXC-02_TC02
class txc_perlaneid_init_repair_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_perlaneid_init_repair_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;

  function new(string name = "txc_perlaneid_init_repair_seq");
    super.new(name);
  endfunction

  task drive_cycle(input bit [4:0] opcode, input bit [1:0] width, input bit start );
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.width_degrade_LTSM_Synch = width;
    seq_item.Start_LTSM_Synch         = start;
    seq_item.RST_n    = 1'b1;
    seq_item.EMPTY    = 1'b1;
    seq_item.EMPTY_2  = 1'b1;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task run_case(input bit [4:0] opcode, input bit [1:0] width );

    // enter valtrainn state
    drive_cycle(opcode, width, 1'b1);
    // locked at the perlane state
    drive_cycle(opcode, width, 1'b0);
    // wait for perlane BFM completion
    while (mon_item.Done_3 !== 1'b1)
      drive_cycle(opcode, width, 1'b0);
    // return to idle
    repeat (2)
      drive_cycle(5'b00000, width, 1'b0);
  endtask

  task body();
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    // _MBINIT_REVERSALMB
    run_case(5'b00110,2'b01);
    run_case(5'b00110,2'b10);
    run_case(5'b00110,2'b11);
    // _MBINIT_REPAIRMB
    run_case(5'b00111,2'b01);
    run_case(5'b00111,2'b10);
    run_case(5'b00111,2'b11);

  endtask
endclass


// TXC-02_TC03
class txc_lfsr_all_opcodes_widths_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_lfsr_all_opcodes_widths_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;

  function new(string name = "txc_lfsr_all_opcodes_widths_seq");
    super.new(name);
  endfunction

  task drive_cycle(input bit [4:0] opcode, input bit [1:0] width, input bit start );
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.width_degrade_LTSM_Synch = width;
    seq_item.Start_LTSM_Synch         = start;
    seq_item.RST_n    = 1'b1;
    seq_item.EMPTY    = 1'b1;
    seq_item.EMPTY_2  = 1'b1;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task run_case(input bit [4:0] opcode, input bit [1:0] width );
    // enter valtrainn state
    drive_cycle(opcode, width, 1'b1);
    // locked at the perlane state
    drive_cycle(opcode, width, 1'b0);
    // wait for perlane BFM completion
    while (mon_item.End_LTSM !== 1'b1)
      drive_cycle(opcode, width, 1'b0);
    // return to idle
    repeat (2)
      drive_cycle(5'b00000, width, 1'b0);
  endtask

  task body();
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    // do not apply width degrade 00, because this is a condition to enter the state so if make it i will never eneter the lfsr state 
    // so i will do to infinite loop in the while loop that check for the end_ltsm signal

   // _MBTRAIN_DATAVREF
    run_case(5'b01001,2'b01);
    run_case(5'b01001,2'b10);
    run_case(5'b01001,2'b11);
    // _MBTRAIN_DATATRAINCENTER1
    run_case(5'b01111,2'b01);
    run_case(5'b01111,2'b10);
    run_case(5'b01111,2'b11);
    // _MBTRAIN_DATATRAINVREF
    run_case(5'b10000,2'b01);
    run_case(5'b10000,2'b10);
    run_case(5'b10000,2'b11);
    // _MBTRAIN_RXDESKEW
    run_case(5'b10001,2'b01);
    run_case(5'b10001,2'b10);
    run_case(5'b10001,2'b11);
    // _MBTRAIN_DATATRAINCENTER2
    run_case(5'b10010,2'b01);
    run_case(5'b10010,2'b10);
    run_case(5'b10010,2'b11);
    // _MBTRAIN_DATATRAINCENTER2
    run_case(5'b10011,2'b01);
    run_case(5'b10011,2'b10);
    run_case(5'b10011,2'b11);

  endtask
endclass

// TXC-02_TC04
class txc_valtrain_retrigger_after_completion_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);

  `uvm_object_utils(txc_valtrain_retrigger_after_completion_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item    mon_item;

  function new(string name = "txc_valtrain_retrigger_after_completion_seq");
    super.new(name);
  endfunction

  task drive_cycle(input bit [4:0] opcode, input bit start);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = start;
    seq_item.width_degrade_LTSM_Synch = 2'b00;
    seq_item.RST_n                    = 1'b1;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();

    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);

    // Initial IDLE state.
    repeat (5)
      drive_cycle(5'b00000, 1'b0);

    // Start the first VALTRAIN operation.
    drive_cycle(5'b00101, 1'b1);

    // Wait for the first completion.
    while (mon_item.Done_1 !== 1'b1)
      drive_cycle(5'b00101, 1'b1);

    // Keep Start high during the completion window.
    repeat (20)
      drive_cycle(5'b00101, 1'b0);

    // Deassert Start and return to IDLE.
    drive_cycle(5'b00000, 1'b0);

  endtask
endclass

// TXC-02_TC05
class txc_lfsr_retrigger_after_completion_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);

  `uvm_object_utils(txc_lfsr_retrigger_after_completion_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item    mon_item;

  bit [4:0] lfsr_opcodes[6] ='{5'b01001, 5'b01111, 5'b10000,5'b10001, 5'b10010, 5'b10011};
  bit [1:0] legal_widths[3] = '{2'b11, 2'b01, 2'b10};
  function new(string name = "txc_lfsr_retrigger_after_completion_seq");
    super.new(name);
  endfunction

  task drive_cycle(input bit [4:0] opcode,input bit start,input bit [1:0] width);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = start;
    seq_item.width_degrade_LTSM_Synch = width;
    seq_item.RST_n                    = 1'b1;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();

    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);
    // initial start from idle state
    repeat (5)
      drive_cycle(5'b00000, 1'b0, 2'b00);

    foreach (lfsr_opcodes[i]) begin
      foreach (legal_widths[j]) begin
        drive_cycle(lfsr_opcodes[i], 1'b1, legal_widths[j]);

        while (mon_item.End_LTSM !== 1'b1)
          drive_cycle(lfsr_opcodes[i], 1'b1, legal_widths[j]);

        repeat (20)
          drive_cycle(lfsr_opcodes[i], 1'b0, legal_widths[j]);

        repeat (5)
          drive_cycle(5'b00000, 1'b0, 2'b00);
      end
    end
  endtask
endclass

// TXC-02_TC06
class txc_perlaneid_retrigger_after_completion_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);

  `uvm_object_utils(txc_perlaneid_retrigger_after_completion_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item    mon_item;

  bit [4:0] perlaneid_opcodes[2] = '{5'b00110, 5'b00111};
  bit [1:0] legal_widths[3]      = '{2'b11, 2'b01, 2'b10};

  function new(string name = "txc_perlaneid_retrigger_after_completion_seq");
    super.new(name);
  endfunction

  task drive_cycle(input bit [4:0] opcode, input bit start, input bit [1:0] width);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.Start_LTSM_Synch         = start;
    seq_item.width_degrade_LTSM_Synch = width;
    seq_item.RST_n                    = 1'b1;
    seq_item.EMPTY                    = 1'b1;
    seq_item.EMPTY_2                  = 1'b1;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);
  endtask

  task body();
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);

    // initial start from idle state
    repeat (5)
      drive_cycle(5'b00000, 1'b0, 2'b00);

    foreach (perlaneid_opcodes[i]) begin
      foreach (legal_widths[j]) begin

        // Start remains high until Done_3
        drive_cycle(perlaneid_opcodes[i], 1'b1, legal_widths[j]);

        while (mon_item.Done_3 !== 1'b1)
          drive_cycle(perlaneid_opcodes[i], 1'b1, legal_widths[j]);

        // keep Start high during completion
        repeat (20)
          drive_cycle(perlaneid_opcodes[i], 1'b0, legal_widths[j]);

        // return to idle
        repeat (5)
          drive_cycle(5'b00000, 1'b0, 2'b00);
      end
    end
  endtask
endclass