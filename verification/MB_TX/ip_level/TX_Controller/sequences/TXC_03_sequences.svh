// TXC-03_TC01
class txc_active_single_chunk_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_active_single_chunk_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item mon_item;

  bit fifo1_empty;
  bit fifo2_empty;

  function new(string name = "txc_active_single_chunk_seq");
    super.new(name);
  endfunction

  task drive_cycle(input logic [1:0] width,input bit start);

    start_item(seq_item);
    seq_item.Opcode_Synch = 5'b10110; // active state (has only 1 opcode)
    seq_item.RST_n = 1'b1;
    seq_item.width_degrade_LTSM_Synch = width;
    seq_item.Start_LTSM_Synch = start;
    seq_item.EMPTY = fifo1_empty;
    seq_item.EMPTY_2 = fifo2_empty;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);

    // update FIFO empty based on the enables
    if (mon_item.RD_EN)
      fifo1_empty = 1'b1;

    if (mon_item.RD_EN_2)
      fifo2_empty = 1'b1;

  endtask

  task wait_for_completion(input logic [1:0] width,input bit start);
    // The byte-mapper pulse triggers the controller's End_LTSM pulse.
    while (mon_item.Done_2 !== 1'b1)
      drive_cycle(width, start);
    while (mon_item.End_LTSM !== 1'b1)
      drive_cycle(width, start);
  endtask

  task run_case(input logic [1:0] width,input bit fifo_select,input bit start);
    // fifo_select = 0: FIFO 1 only
    // fifo_select = 1: FIFO 2 only
    fifo1_empty = fifo_select;
    fifo2_empty = !fifo_select;
    // Apply ACTIVE opcode and wait for natural completion.
    drive_cycle(width, start);
    wait_for_completion(width, start);
    // Return to IDLE.
    drive_cycle(width, start);
    drive_cycle(width, start);

  endtask

  task body();

    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    mon_item = TX_Controller_mon_sequence_item::type_id::create("mon_item");
    // FIFO 1 only, Start = 0
    run_case(2'b11, 1'b0, 1'b0);
    run_case(2'b01, 1'b0, 1'b0);
    run_case(2'b10, 1'b0, 1'b0);
    // FIFO 1 only, Start = 1
    run_case(2'b11, 1'b0, 1'b1);
    run_case(2'b01, 1'b0, 1'b1);
    run_case(2'b10, 1'b0, 1'b1);
    // FIFO 2 only, Start = 0
    run_case(2'b11, 1'b1, 1'b0);
    run_case(2'b01, 1'b1, 1'b0);
    run_case(2'b10, 1'b1, 1'b0);
    // FIFO 2 only, Start = 1
    run_case(2'b11, 1'b1, 1'b1);
    run_case(2'b01, 1'b1, 1'b1);
    run_case(2'b10, 1'b1, 1'b1);
  endtask

endclass



// TXC-03_TC02
class txc_active_dual_fifo_priority_seq extends uvm_sequence #(TX_Controller_driver_sequence_item);
  `uvm_object_utils(txc_active_dual_fifo_priority_seq)
  `uvm_declare_p_sequencer(TX_Controller_sequencer)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_mon_sequence_item    mon_item;

  bit fifo1_empty;
  bit fifo2_empty;
  randc bit [1:0] width_value;
  function new(string name = "txc_active_dual_fifo_priority_seq");
    super.new(name);
  endfunction

  task drive_cycle(input bit [4:0] opcode);
    start_item(seq_item);
    seq_item.Opcode_Synch             = opcode;
    seq_item.EMPTY                    = fifo1_empty;
    seq_item.EMPTY_2                  = fifo2_empty;
    seq_item.width_degrade_LTSM_Synch = width_value;
    seq_item.RST_n                    = 1'b1;
    seq_item.Start_LTSM_Synch         = 1'b0;
    finish_item(seq_item);
    p_sequencer.seqr_aport.write(seq_item);
    p_sequencer.mon_analysis_fifo.get(mon_item);

    if (mon_item.RD_EN)
      fifo1_empty = 1'b1;

    if (mon_item.RD_EN_2)
      fifo2_empty = 1'b1;

  endtask

  task body();
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
    seq_item.constraint_mode(0);
    // start from idle state
    fifo1_empty = 1'b1;
    fifo2_empty = 1'b1;

    repeat (5)
      drive_cycle(5'b00000);
    // test all three legal widths.
    repeat (3) begin

      if (!this.randomize(width_value) with { width_value inside {2'b01, 2'b10, 2'b11};})`uvm_fatal("TXC-03_TC02", "Width randomization failed")

      // both FIFOs start non-empty
      fifo1_empty = 1'b0;
      fifo2_empty = 1'b0;

      drive_cycle(5'b10110);

      // FIFO1 must be selected first.
      while (mon_item.RD_EN !== 1'b1 && mon_item.RD_EN_2 !== 1'b1)
        drive_cycle(5'b10110);

      if (mon_item.RD_EN_2 && !mon_item.RD_EN)
        `uvm_error("FIFO_PRIORITY", "FIFO2 was selected before FIFO1")

      // FIFO2 must wait until FIFO1 chunk completes.
      while (mon_item.Done_2 !== 1'b1) begin
        if (mon_item.RD_EN_2)
          `uvm_error("FIFO_PRIORITY", "FIFO2 was selected before FIFO1 completed")

        drive_cycle(5'b10110);
      end
      while (mon_item.End_LTSM !== 1'b1)
        drive_cycle(5'b10110);

      // wait for FIFO2 to be selected.
      while (mon_item.RD_EN_2 !== 1'b1)
        drive_cycle(5'b10110);

      while (mon_item.Done_2 !== 1'b1)
        drive_cycle(5'b10110);
      while (mon_item.End_LTSM !== 1'b1)
        drive_cycle(5'b10110);

      fifo1_empty = 1'b1;
      fifo2_empty = 1'b1;

      repeat (3)
        drive_cycle(5'b00000);
    end
  endtask
endclass