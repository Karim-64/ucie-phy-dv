`ifndef PERLANEID_GENERATOR_SCOREBOARD_SVH
`define PERLANEID_GENERATOR_SCOREBOARD_SVH

class PerLaneID_Generator_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(PerLaneID_Generator_scoreboard)
  uvm_analysis_export  #(PerLaneID_Generator_sequence_item) PerLaneID_Generator_analysis_export;
  uvm_tlm_analysis_fifo#(PerLaneID_Generator_sequence_item) PerLaneID_Generator_analysis_fifo;

  PerLaneID_Generator_sequence_item seq_item;

  // expected outputs 
  bit [7:0] Lanes_expected [15:0];
  bit [7:0] Valid_expected;
  bit VLD_SER_EN_expected;
  bit LANE_SER_EN_expected;
  bit Done_3_expected;
  // internal signlas 
  bit [15:0] mapped_lanes [15:0];  // save the 16 bits pattern
  logic [1:0] registered_width;    // register the width degrade during the test
  bit done_pulses_on_last_cycle = 1'b1;
  int byte_counter;               // A counter that manage cycle boundaries and byte emission
  int iteration_counter;         // A counter that tracks how many 16-bit pattern transmissions have occurred
  bit flag;                     //A one-bit flag is used to prevent further transmissions once training is completed
  bit upper_byte_cycles;       // differentaite between the upper and lower bytes
  // error and correct counters
  int correct_counter;
  int error_counter;

  function new(string name = "PerLaneID_Generator_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    PerLaneID_Generator_analysis_export = new("PerLaneID_Generator_analysis_export", this);
    PerLaneID_Generator_analysis_fifo   = new("PerLaneID_Generator_analysis_fifo",this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    PerLaneID_Generator_analysis_export.connect(PerLaneID_Generator_analysis_fifo.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    // Prime the model at the first clock edge before checking registered outputs.
    PerLaneID_Generator_analysis_fifo.get(seq_item);
    reference_model(seq_item);
    forever begin
      PerLaneID_Generator_analysis_fifo.get(seq_item);
      check_data(seq_item);
      reference_model(seq_item);
      
    end
  endtask


// reference_model task
task reference_model(PerLaneID_Generator_sequence_item seq_item);

  // generate pattern structure 
  for(int i=0;i<16;i++)begin
    mapped_lanes[i] = (seq_item.PerLaneID_EN == 1)? ({4'b1010, i[7:0], 4'b1010}): 0;
  end

  // disabled all outputs and internal signals when PerLaneID_EN is disabled
  if (seq_item.PerLaneID_EN !== 1'b1) begin
    // The DUT samples the synchronized width only on disabled
    registered_width = seq_item.width_degrade_LTSM_Synch;
    for (int i = 0;i<16 ;i++) begin
      Lanes_expected[i] = 0;
    end
    Valid_expected        = 0;
    VLD_SER_EN_expected   = 0;
    LANE_SER_EN_expected  = 0;
    Done_3_expected       = 0;
    byte_counter          = 0;
    iteration_counter     = 0;
    flag                  = 0;
    upper_byte_cycles     = 0;
  end
  else begin
    if(byte_counter == 0)begin
      if(~flag)begin // end of the 2048 is not reached yet
        if(iteration_counter < 256)begin // 256 because each iteration is 2 bytes upper and lower
          byte_counter = byte_counter + 1; // update byte counter 
          // First Cycle (Lower Byte) 
          if(upper_byte_cycles == 0)begin 
            // choose degrdation lanes after width degrdation negotiation
            width_degrdation(upper_byte_cycles);
            upper_byte_cycles = 1; // set it to one for the next time to choose the upper byte
          end
          else if(upper_byte_cycles == 1)begin // Second Cycle (Upper Byte) 
            // choose degrdation lanes after width degrdation negotiation
            width_degrdation(upper_byte_cycles);
            upper_byte_cycles = 0; // set it to zero for the next time to choose the lower byte
          end
          if(iteration_counter == 255)begin // last iteraion
            Done_3_expected = ~done_pulses_on_last_cycle;
            flag            = 1;
          end
          else begin
            iteration_counter = iteration_counter + 1;
            Done_3_expected = 0;
          end
        end
        else begin // end of the 256 iteration, disabled all outputs
          for (int i = 0;i<16 ;i++) begin
            Lanes_expected[i] = 0;
          end
          Valid_expected        = 0;
          VLD_SER_EN_expected   = 0;
          LANE_SER_EN_expected  = 0;
          Done_3_expected       = 0;
          flag                  = 1; // end of the iteratiuons
        end
      end
      else begin // clear outputs after the final byte event
        for (int i = 0;i<16 ;i++) begin
          Lanes_expected[i] = 0;
        end
        Valid_expected        = 0;
        VLD_SER_EN_expected   = 0;
        LANE_SER_EN_expected  = 0;
        Done_3_expected       = 0;
      end
    end
    else begin
      if(byte_counter == 7)begin // end of th byte
        byte_counter = 0;
        if (flag && done_pulses_on_last_cycle)
          Done_3_expected = 1'b1;
      end
      else begin
        byte_counter = byte_counter + 1; // increment the byte_counter
      end
    end
  end
endtask

task width_degrdation(input bit upper_byte);
  if(upper_byte == 0)begin
    case (registered_width)
    0:begin // all lanes are zero
      for(int i=0;i<16;i++)begin
        Lanes_expected[i] = 0;
      end
      Valid_expected = 0;
      VLD_SER_EN_expected = 0;
      LANE_SER_EN_expected = 0;
      Done_3_expected = 0;
      end
    1:begin // lower lanes [7:0]
      for(int i=0;i<8;i++)begin
        Lanes_expected[i] = mapped_lanes[i][7:0];
      end
      for(int i=8;i<16;i++)begin
        Lanes_expected[i] = 0;
      end
      Valid_expected = 8'b00001111;
      VLD_SER_EN_expected = 1;
      LANE_SER_EN_expected = 1;
      Done_3_expected = 0;
      end
    2:begin // upper lanes [15:8]
      for(int i=8;i<16;i++)begin
        Lanes_expected[i] = mapped_lanes[i][7:0];
      end
      for(int i=0;i<8;i++)begin
        Lanes_expected[i] = 0;
      end
      Valid_expected = 8'b00001111;
      VLD_SER_EN_expected = 1;
      LANE_SER_EN_expected = 1;
      Done_3_expected = 0;
      end
    3:begin // full width
      for(int i=0;i<16;i++)begin
        Lanes_expected[i] = mapped_lanes[i][7:0];
      end
      Valid_expected = 8'b00001111;
      VLD_SER_EN_expected = 1;
      LANE_SER_EN_expected = 1;
      Done_3_expected = 0;                
      end              
    endcase
  end
  else if(upper_byte == 1)begin
    case (registered_width)
    0:begin // all lanes are zero
      for(int i=0;i<16;i++)begin
        Lanes_expected[i] = 0;
      end
      Valid_expected = 0;
      VLD_SER_EN_expected = 0;
      LANE_SER_EN_expected = 0;
      Done_3_expected = 0;
      end
    1:begin // lower lanes [7:0]
      for(int i=0;i<8;i++)begin
        Lanes_expected[i] = mapped_lanes[i][15:8];
      end
      for(int i=8;i<16;i++)begin
        Lanes_expected[i] = 0;
      end
      Valid_expected = 8'b00001111;
      VLD_SER_EN_expected = 1;
      LANE_SER_EN_expected = 1;
      Done_3_expected = 0;
      end
    2:begin // upper lanes [15:8]
      for(int i=8;i<16;i++)begin
        Lanes_expected[i] = mapped_lanes[i][15:8];
      end
      for(int i=0;i<8;i++)begin
        Lanes_expected[i] = 0;
      end
      Valid_expected = 8'b00001111;
      VLD_SER_EN_expected = 1;
      LANE_SER_EN_expected = 1;
      Done_3_expected = 0;
      end
    3:begin // full width
      for(int i=0;i<16;i++)begin
        Lanes_expected[i] = mapped_lanes[i][15:8];
      end
      Valid_expected = 8'b00001111;
      VLD_SER_EN_expected = 1;
      LANE_SER_EN_expected = 1;
      Done_3_expected = 0;                
      end              
    endcase
  end
endtask

task check_data(PerLaneID_Generator_sequence_item seq_item);

  if ((Lanes_expected[0]    !== seq_item.Lanes[0]) ||
      (Lanes_expected[1]    !== seq_item.Lanes[1]) ||
      (Lanes_expected[2]    !== seq_item.Lanes[2]) ||
      (Lanes_expected[3]    !== seq_item.Lanes[3]) ||
      (Lanes_expected[4]    !== seq_item.Lanes[4]) ||
      (Lanes_expected[5]    !== seq_item.Lanes[5]) ||
      (Lanes_expected[6]    !== seq_item.Lanes[6]) ||
      (Lanes_expected[7]    !== seq_item.Lanes[7]) ||
      (Lanes_expected[8]    !== seq_item.Lanes[8]) ||
      (Lanes_expected[9]    !== seq_item.Lanes[9]) ||
      (Lanes_expected[10]   !== seq_item.Lanes[10]) ||
      (Lanes_expected[11]   !== seq_item.Lanes[11]) ||
      (Lanes_expected[12]   !== seq_item.Lanes[12]) ||
      (Lanes_expected[13]   !== seq_item.Lanes[13]) ||
      (Lanes_expected[14]   !== seq_item.Lanes[14]) ||
      (Lanes_expected[15]   !== seq_item.Lanes[15]) ||
      (Valid_expected       !== seq_item.Valid) ||
      (VLD_SER_EN_expected  !== seq_item.VLD_SER_EN) ||
      (LANE_SER_EN_expected !== seq_item.LANE_SER_EN) 
      ||(Done_3_expected      !== seq_item.Done_3)
      ) begin

    $display("time=%t, PerLaneID_EN=%b, width_degrade_LTSM_Synch=%b, expected_width_for_sample=%b",$time, seq_item.PerLaneID_EN, seq_item.width_degrade_LTSM_Synch, registered_width);

    $display("Valid=%b, Valid_expected=%b, VLD_SER_EN=%b, VLD_SER_EN_expected=%b",seq_item.Valid, Valid_expected,
    seq_item.VLD_SER_EN, VLD_SER_EN_expected);

    $display("LANE_SER_EN=%b, LANE_SER_EN_expected=%b, Done_3=%b, Done_3_expected=%b",seq_item.LANE_SER_EN, LANE_SER_EN_expected,
             seq_item.Done_3, Done_3_expected);

    for (int i = 0; i < 16; i++) begin
      if (Lanes_expected[i] !== seq_item.Lanes[i]) begin
        $display("Lane[%0d]=%b, Lane_expected[%0d]=%b",i, seq_item.Lanes[i], i, Lanes_expected[i]);
      end
    end
    error_counter++;
  end
  else begin
    correct_counter++;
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

`endif // PERLANEID_GENERATOR_SCOREBOARD_SVH





















/*`ifndef PERLANEID_GENERATOR_SCOREBOARD_SVH
`define PERLANEID_GENERATOR_SCOREBOARD_SVH

class PerLaneID_Generator_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(PerLaneID_Generator_scoreboard)
  uvm_analysis_export  #(PerLaneID_Generator_sequence_item) PerLaneID_Generator_analysis_export;
  uvm_tlm_analysis_fifo#(PerLaneID_Generator_sequence_item) PerLaneID_Generator_analysis_fifo;

  PerLaneID_Generator_sequence_item seq_item;
  PerLaneID_Generator_sequence_item prev_seq_item;
  PerLaneID_Generator_sequence_item queued_seq_item;
  PerLaneID_Generator_sequence_item seq_item_q[$];

  // expected outputs 
  bit [7:0] Lanes_expected [15:0];
  bit [7:0] Valid_expected;
  bit VLD_SER_EN_expected;
  bit LANE_SER_EN_expected;
  bit Done_3_expected;
  // internal signlas 
  bit [15:0] mapped_lanes [15:0];  // save the 16 bits pattern
  int byte_counter;               // A counter that manage cycle boundaries and byte emission
  int iteration_counter;         // A counter that tracks how many 16-bit pattern transmissions have occurred
  bit flag;                     //A one-bit flag is used to prevent further transmissions once training is completed
  bit upper_byte_cycles;       // differentaite between the upper and lower bytes
  // error and correct counters
  int correct_counter;
  int error_counter;

  function new(string name = "PerLaneID_Generator_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    PerLaneID_Generator_analysis_export = new("PerLaneID_Generator_analysis_export", this);
    PerLaneID_Generator_analysis_fifo   = new("PerLaneID_Generator_analysis_fifo",this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    PerLaneID_Generator_analysis_export.connect(PerLaneID_Generator_analysis_fifo.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    // drop first transaction
    PerLaneID_Generator_analysis_fifo.get(seq_item);
    forever begin
      PerLaneID_Generator_analysis_fifo.get(seq_item);
      //process_transaction(seq_item);
      check_data(seq_item);
      reference_model(seq_item);
      
    end
  endtask

  task process_transaction(PerLaneID_Generator_sequence_item seq_item);

    if(seq_item_q.size() > 0)begin
      prev_seq_item = seq_item_q.pop_front();
      for (int i = 0; i < 16; i++) begin
          prev_seq_item.Lanes[i] = seq_item.Lanes[i];
      end
      prev_seq_item.Valid = seq_item.Valid;
      prev_seq_item.VLD_SER_EN = seq_item.VLD_SER_EN;
      prev_seq_item.LANE_SER_EN = seq_item.LANE_SER_EN;
      prev_seq_item.Done_3 = seq_item.Done_3;

      // call reference model and check output tasks 
      reference_model(prev_seq_item);
      check_data(prev_seq_item);
    end
    queued_seq_item = PerLaneID_Generator_sequence_item::type_id::create("queued_seq_item");
    queued_seq_item.PerLaneID_EN             = seq_item.PerLaneID_EN;
    queued_seq_item.width_degrade_LTSM_Synch = seq_item.width_degrade_LTSM_Synch;
    seq_item_q.push_back(queued_seq_item);
  endtask

  // reference_model task
  task reference_model(PerLaneID_Generator_sequence_item seq_item);

    // generate pattern structure 
    for(int i=0;i<16;i++)begin
      mapped_lanes[i] = (seq_item.PerLaneID_EN == 1)? ({4'b1010, i[7:0] , 4'b1010}): 0;
    end
    // disabled all outputs and internal signals when PerLaneID_EN is disabled
    if(seq_item.PerLaneID_EN == 0)begin
      for (int i = 0;i<16 ;i++) begin
        Lanes_expected[i] = 0;
      end
      Valid_expected        = 0;
      VLD_SER_EN_expected   = 0;
      LANE_SER_EN_expected  = 0;
      Done_3_expected       = 0;
      byte_counter          = 0;
      iteration_counter     = 0;
      flag                  = 0;
      upper_byte_cycles     = 0;
    end
    else begin
      if(byte_counter == 0)begin // indecates the 2 byte positions
        if(~flag)begin // end of the 2048 is not reached yet
          if(iteration_counter < 256)begin // 256 because each iteration is 2 bytes upper and lower
            byte_counter = byte_counter + 1; // update byte counter 
            // First Cycle (Lower Byte) 
            if(upper_byte_cycles == 0)begin 

              upper_byte_cycles = 1; // set it to one for the next time to choose the upper byte
              // choose degrdation lanes after width degrdation negotiation
              case (seq_item.width_degrade_LTSM_Synch)
              0:begin // all lanes are zero
                for(int i=0;i<16;i++)begin
                  Lanes_expected[i] = 0;
                end
                Valid_expected = 0;
                VLD_SER_EN_expected = 0;
                LANE_SER_EN_expected = 0;
                Done_3_expected = 0;
                end
              1:begin // lower lanes [7:0]
                for(int i=0;i<8;i++)begin
                  Lanes_expected[i] = mapped_lanes[i][7:0];
                end
                for(int i=8;i<16;i++)begin
                  Lanes_expected[i] = 0;
                end
                Valid_expected = 8'b00001111;
                VLD_SER_EN_expected = 1;
                LANE_SER_EN_expected = 1;
                Done_3_expected = 0;
                end
              2:begin // upper lanes [15:8]
                for(int i=8;i<16;i++)begin
                  Lanes_expected[i] = mapped_lanes[i][7:0];
                end
                for(int i=0;i<8;i++)begin
                  Lanes_expected[i] = 0;
                end
                Valid_expected = 8'b00001111;
                VLD_SER_EN_expected = 1;
                LANE_SER_EN_expected = 1;
                Done_3_expected = 0;
                end
              3:begin // full width
                for(int i=0;i<16;i++)begin
                  Lanes_expected[i] = mapped_lanes[i][7:0];
                end
                Valid_expected = 8'b00001111;
                VLD_SER_EN_expected = 1;
                LANE_SER_EN_expected = 1;
                Done_3_expected = 0;                
                end              
              endcase
            end
            else if(upper_byte_cycles == 1)begin // Second Cycle (Upper Byte) 

              upper_byte_cycles = 0; // set it to zero for the next time to choose the lower byte
              // choose degrdation lanes after width degrdation negotiation
              case (seq_item.width_degrade_LTSM_Synch)
              0:begin // all lanes are zero
                for(int i=0;i<16;i++)begin
                  Lanes_expected[i] = 0;
                end
                Valid_expected = 0;
                VLD_SER_EN_expected = 0;
                LANE_SER_EN_expected = 0;
                Done_3_expected = 0;
                end
              1:begin // lower lanes [7:0]
                for(int i=0;i<8;i++)begin
                  Lanes_expected[i] = mapped_lanes[i][15:8];
                end
                for(int i=8;i<16;i++)begin
                  Lanes_expected[i] = 0;
                end
                Valid_expected = 8'b00001111;
                VLD_SER_EN_expected = 1;
                LANE_SER_EN_expected = 1;
                Done_3_expected = 0;
                end
              2:begin // upper lanes [15:8]
                for(int i=8;i<16;i++)begin
                  Lanes_expected[i] = mapped_lanes[i][15:8];
                end
                for(int i=0;i<8;i++)begin
                  Lanes_expected[i] = 0;
                end
                Valid_expected = 8'b00001111;
                VLD_SER_EN_expected = 1;
                LANE_SER_EN_expected = 1;
                Done_3_expected = 0;
                end
              3:begin // full width
                for(int i=0;i<16;i++)begin
                  Lanes_expected[i] = mapped_lanes[i][15:8];
                end
                Valid_expected = 8'b00001111;
                VLD_SER_EN_expected = 1;
                LANE_SER_EN_expected = 1;
                Done_3_expected = 0;                
                end              
              endcase
            end
            iteration_counter = iteration_counter + 1;
            if(iteration_counter == 256)begin
              Done_3_expected = 1;
            end
            else begin
              Done_3_expected = 0;
            end
          end
          else begin // end of the 256 iteration, disabled all outputs
            for (int i = 0;i<16 ;i++) begin
              Lanes_expected[i] = 0;
            end
            Valid_expected        = 0;
            VLD_SER_EN_expected   = 0;
            //LANE_SER_EN_expected  = 0; // should bug
            Done_3_expected       = 0;
            flag                  = 1; // end of the iteratiuons
          end
        end
      end
      else begin
        byte_counter = byte_counter + 1; // increment the byte_counter
        if(byte_counter == 8)begin // end of th byte
          byte_counter = 0;
          
        end
      end
    end
  endtask

task check_data(PerLaneID_Generator_sequence_item seq_item);

  if ((Lanes_expected[0]    !== seq_item.Lanes[0]) ||
      (Lanes_expected[1]    !== seq_item.Lanes[1]) ||
      (Lanes_expected[2]    !== seq_item.Lanes[2]) ||
      (Lanes_expected[3]    !== seq_item.Lanes[3]) ||
      (Lanes_expected[4]    !== seq_item.Lanes[4]) ||
      (Lanes_expected[5]    !== seq_item.Lanes[5]) ||
      (Lanes_expected[6]    !== seq_item.Lanes[6]) ||
      (Lanes_expected[7]    !== seq_item.Lanes[7]) ||
      (Lanes_expected[8]    !== seq_item.Lanes[8]) ||
      (Lanes_expected[9]    !== seq_item.Lanes[9]) ||
      (Lanes_expected[10]   !== seq_item.Lanes[10]) ||
      (Lanes_expected[11]   !== seq_item.Lanes[11]) ||
      (Lanes_expected[12]   !== seq_item.Lanes[12]) ||
      (Lanes_expected[13]   !== seq_item.Lanes[13]) ||
      (Lanes_expected[14]   !== seq_item.Lanes[14]) ||
      (Lanes_expected[15]   !== seq_item.Lanes[15]) ||
      (Valid_expected       !== seq_item.Valid) ||
      (VLD_SER_EN_expected  !== seq_item.VLD_SER_EN) ||
      (LANE_SER_EN_expected !== seq_item.LANE_SER_EN) 
      ||(Done_3_expected      !== seq_item.Done_3)
      ) begin

    $display("time=%t, PerLaneID_EN=%b, width_degrade_LTSM_Synch=%b",$time, seq_item.PerLaneID_EN,seq_item.width_degrade_LTSM_Synch);

    $display("Valid=%b, Valid_expected=%b, VLD_SER_EN=%b, VLD_SER_EN_expected=%b",seq_item.Valid, Valid_expected,
    seq_item.VLD_SER_EN, VLD_SER_EN_expected);

    $display("LANE_SER_EN=%b, LANE_SER_EN_expected=%b, Done_3=%b, Done_3_expected=%b",seq_item.LANE_SER_EN, LANE_SER_EN_expected,
             seq_item.Done_3, Done_3_expected);

    for (int i = 0; i < 16; i++) begin
      if (Lanes_expected[i] !== seq_item.Lanes[i]) begin
        $display("Lane[%0d]=%b, Lane_expected[%0d]=%b",i, seq_item.Lanes[i], i, Lanes_expected[i]);
      end
    end
    error_counter++;
  end
  else begin
    correct_counter++;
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

`endif // PERLANEID_GENERATOR_SCOREBOARD_SVH
*/