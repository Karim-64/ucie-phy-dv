`ifndef VALTRAIN_GENERATOR_SCOREBOARD_SVH
`define VALTRAIN_GENERATOR_SCOREBOARD_SVH

class VALTRAIN_Generator_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(VALTRAIN_Generator_scoreboard)
  //uvm_analysis_imp#(VALTRAIN_Generator_sequence_item, VALTRAIN_Generator_scoreboard) sb_aimp;
  uvm_analysis_export #(VALTRAIN_Generator_sequence_item) valid_train_generator_analysis_export;
  uvm_tlm_analysis_fifo #(VALTRAIN_Generator_sequence_item) valid_train_generator_analysis_fifo;

  VALTRAIN_Generator_sequence_item seq_item;
  VALTRAIN_Generator_sequence_item prev_seq_item;
  VALTRAIN_Generator_sequence_item seq_item_q[$];

  // expected output variable
  logic [7:0] Valid_expected;
  logic VLD_SER_EN_expected;
  logic Done_1_expected;
  // internal counters 
  int byte_count;
  int iteration_count;

  // error and correct counters
  int correct_counter;
  int error_counter;
 

  function new(string name = "VALTRAIN_Generator_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    //sb_aimp = new("sb_aimp", this);
    valid_train_generator_analysis_export = new("valid_train_generator_analysis_export",this);
    valid_train_generator_analysis_fifo   = new("valid_train_generator_analysis_fifo",this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    valid_train_generator_analysis_export.connect(valid_train_generator_analysis_fifo.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    // drop first transaction
    valid_train_generator_analysis_fifo.get(seq_item);
    forever begin
      valid_train_generator_analysis_fifo.get(seq_item);
      process_transaction(seq_item);
    end
  endtask

    task process_transaction(input VALTRAIN_Generator_sequence_item t);
        VALTRAIN_Generator_sequence_item queued_seq_item;

            if (seq_item_q.size() > 0) begin
                prev_seq_item = seq_item_q.pop_front();
                prev_seq_item.Valid      = t.Valid;
                prev_seq_item.Done_1     = t.Done_1;
                prev_seq_item.VLD_SER_EN = t.VLD_SER_EN;
                reference_model(prev_seq_item);
                check_data(prev_seq_item);
                
            end

            // Save an independent input snapshot for matching next cycle's outputs.
            queued_seq_item = VALTRAIN_Generator_sequence_item::type_id::create("queued_seq_item");
            queued_seq_item.VALTRAIN_EN    = t.VALTRAIN_EN;
            seq_item_q.push_back(queued_seq_item);
        
    endtask

task reference_model(input VALTRAIN_Generator_sequence_item seq_item);

  // if VALTRAIN_EN is disabled, reset the outputs and internal counters
  if (seq_item.VALTRAIN_EN == 1'b0) begin
    Valid_expected      = 8'b0;
    VLD_SER_EN_expected = 1'b0;
    Done_1_expected     = 1'b0;
    byte_count      = 0;
    iteration_count = 0;
  end
  else begin
  // check the current byte position 
  if (byte_count == 0) begin

    if (iteration_count < 128) begin
      byte_count = byte_count + 1;        // increment the byte counter
      Valid_expected      = 8'b0000_1111; // Generate the Valid pattern 
      VLD_SER_EN_expected = 1'b1;         // enable serializer enable
      iteration_count = iteration_count + 1;
      Done_1_expected = 1'b0;
    end
    else begin
      // Stop generating the pattern after 128 iterations
      Valid_expected      = 8'b0;
      VLD_SER_EN_expected = 1'b0;
      Done_1_expected     = 1'b0;
    end
  end
  else begin 
    byte_count = byte_count + 1; // increment the byte counter
    if (byte_count == 8) begin    // Wrap the byte counter back to zero after reaching 8
      byte_count = 0;
      if (iteration_count == 128)
        Done_1_expected = 1'b1;
      else
        Done_1_expected = 1'b0;
    end
    else begin
      Done_1_expected = 1'b0;
    end
  end
  end
endtask


  task check_data(VALTRAIN_Generator_sequence_item seq_item);
    if((Valid_expected !== seq_item.Valid) || (VLD_SER_EN_expected !== seq_item.VLD_SER_EN) 
    || (Done_1_expected !== seq_item.Done_1)
       )begin
      $display("time=%t,VALTRAIN_EN=%d,Valid=%d,Valid_expected=%d,VLD_SER_EN=%d,VLD_SER_EN_expected=%d,Done_1=%d,Done_1_expected=%d",$time,
      seq_item.VALTRAIN_EN,seq_item.Valid,Valid_expected,seq_item.VLD_SER_EN,VLD_SER_EN_expected,seq_item.Done_1,Done_1_expected);
      error_counter ++;
    end
    else begin
      correct_counter ++;
    end
  endtask


  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    $display("==================================================");
    $display("    Validtrain Generator SCOREBOARD SUMMARY       ");
    $display("==================================================");
    $display(" Successful Matches : %0d", correct_counter);
    $display(" Mismatches/Errors  : %0d", error_counter);
    $display("==================================================");
  endfunction
endclass

`endif // VALTRAIN_GENERATOR_SCOREBOARD_SVH
