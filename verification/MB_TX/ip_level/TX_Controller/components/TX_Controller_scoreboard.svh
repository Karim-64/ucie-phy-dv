`ifndef TX_CONTROLLER_SCOREBOARD_SVH
`define TX_CONTROLLER_SCOREBOARD_SVH

class TX_Controller_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(TX_Controller_scoreboard)
  uvm_analysis_export #(TX_Controller_mon_sequence_item)   TX_Controller_analysis_export;
  uvm_tlm_analysis_fifo #(TX_Controller_mon_sequence_item) TX_Controller_analysis_fifo;

  TX_Controller_mon_sequence_item seq_item;

  // expected outputs 
  logic VALTRAIN_EN_expected  = 1'b0;
  logic BYTE_MAP_EN_expected  = 1'b0;
  logic PerLaneID_EN_expected = 1'b0;
  logic PN_EN_expected        = 1'b0;
  logic Scramble_EN_expected  = 1'b0;
  logic [1:0] SEL_1_expected  = 2'b00;
  logic SEL_2_expected        = 1'b0;
  logic SEL_5_expected        = 1'b0;
  logic End_LTSM_expected     = 1'b0;
  logic RD_EN_expected        = 1'b0;
  logic RD_EN_2_expected      = 1'b0;

  // internal signals 
  int lfsr_counter;
  bit lfsr_flag;
  bit done_flag;
  typedef enum logic[2:0] {IDLE=3'b000,VALTRAIN = 3'b001,PerLaneID = 3'b010,LFSR = 3'b011,ACTIVE = 3'b100} states_e; // states
  states_e cs;  // current state
  states_e ns; //  next state
  // counters
  int correct_counter;
  int error_counter;
  

  function new(string name = "TX_Controller_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // TODO: Instantiate components if needed
    TX_Controller_analysis_export = new("TX_Controller_analysis_export",this);
    TX_Controller_analysis_fifo   = new("TX_Controller_analysis_fifo",this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    // TODO: Add connection logic if needed
    TX_Controller_analysis_export.connect(TX_Controller_analysis_fifo.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    // drop first transaction
    TX_Controller_analysis_fifo.get(seq_item);
    forever begin
      TX_Controller_analysis_fifo.get(seq_item);
      reference_model(seq_item);
      check_data(seq_item);
    end
  endtask

task reference_model(TX_Controller_mon_sequence_item seq_item);
// opcodes
/* _RESET, _SBINIT, _MBINIT_PARAM, _MBINIT_CAL, _MBINIT_REPAIRCLK,
   _MBTRAIN_SPEEDIDLE, _MBTRAIN_TXSELFCAL, _MBTRAIN_RXCLKCAL,
   _MBTRAIN_REPAIR, _LINKINIT, _PHYRETRAIN, _TRAINERROR*/
bit idle_op     = (seq_item.Opcode_Synch inside {[5'b00000 : 5'b00100],[5'b01010 : 5'b01100],5'b10100,5'b10101,5'b10111,5'b11000});
// _MBINIT_REPAIRVAL, _MBTRAIN_VALVREF, _MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF
bit valid_op    = (seq_item.Opcode_Synch inside {5'b00101,5'b01000,5'b01101,5'b01110});
// _MBINIT_REVERSALMB, _MBINIT_REPAIRMB
bit perlane_op  = (seq_item.Opcode_Synch inside {5'b00110,5'b00111});
/* _MBTRAIN_DATAVREF, _MBTRAIN_DATATRAINCENTER1, _MBTRAIN_DATATRAINVREF,
   _MBTRAIN_RXDESKEW, _MBTRAIN_DATATRAINCENTER2, _MBTRAIN_LINKSPEED*/
bit lfsr_op     = (seq_item.Opcode_Synch inside {5'b01001,[5'b01111 : 5'b10011]});
// _ACTIVE
bit active_op   = (seq_item.Opcode_Synch == 5'b10110);
// Reserved Opcodes
bit unmapped_op = (seq_item.Opcode_Synch inside {[5'b11001 : 5'b11111]});
// invalid width degrade ==0
bit width_valid = (seq_item.width_degrade_LTSM_Synch != 2'b00);

// state memorey
if(~seq_item.RST_n)begin
  cs = IDLE;
end
else begin
  cs = ns;
end

// End_LTSM logic
if(lfsr_flag || done_flag)begin
  End_LTSM_expected = 1'b1;
end
else begin
  End_LTSM_expected = 1'b0;
end

// state transition
case (cs)
  IDLE:begin
        if ((idle_op) || (unmapped_op)) begin
          ns = IDLE;
        end
        else if((valid_op) && (seq_item.Start_LTSM_Synch))begin
          ns = VALTRAIN; // we do not do width degrdation here so it is independent on it 
        end
        else if((perlane_op) && (seq_item.Start_LTSM_Synch) && (width_valid))begin
          ns = PerLaneID;
        end
        else if((lfsr_op) && (seq_item.Start_LTSM_Synch) && (width_valid))begin
          ns = LFSR;
        end
        else if((active_op) && (~seq_item.EMPTY || ~seq_item.EMPTY_2) && (width_valid))begin
          ns = ACTIVE; // do not need Start_LTSM_Synch in the active, because all link initialization and training already done
        end
        else begin
          ns = IDLE;
        end
      end
  LFSR:begin
        if(End_LTSM_expected)begin
          ns  = IDLE;
        end
        else if(~End_LTSM_expected)begin
          ns = LFSR;
        end
      end
  VALTRAIN:begin
        if(End_LTSM_expected)begin
          ns  = IDLE;
        end
        else if(~End_LTSM_expected)begin
          ns = VALTRAIN;
        end
      end
    PerLaneID:begin
        if(End_LTSM_expected)begin
          ns  = IDLE;
        end
        else if(~End_LTSM_expected)begin
          ns = PerLaneID;
        end       
      end
    ACTIVE:begin
        if(End_LTSM_expected)begin
          ns  = IDLE;
        end
        else if(~End_LTSM_expected)begin
          ns = ACTIVE;
        end       
      end
  default:begin
        ns  = IDLE;
      end
endcase

// output logic block
case (cs)
  IDLE:begin // disable all outputs
    VALTRAIN_EN_expected  = 1'b0;
    BYTE_MAP_EN_expected  = 1'b0;
    PerLaneID_EN_expected = 1'b0; 
    PN_EN_expected        = 1'b0;
    Scramble_EN_expected  = 1'b0;
    SEL_1_expected        = 2'b0;
    SEL_2_expected        = 1'b0;
    SEL_5_expected        = 1'b0;
    RD_EN_expected        = 1'b0;
    RD_EN_2_expected      = 1'b0;
    End_LTSM_expected     = 1'b0;
    // give the first fifo highest priority than the second one
    // assert these outputs in the idle state, to read the data immediatly when enter the active state
    if((active_op) && (width_valid) && (~seq_item.EMPTY))begin
      RD_EN_expected = 1'b1;
      SEL_5_expected   = 1'b0;
    end
    else if((active_op) && (width_valid) && (seq_item.EMPTY) && (~seq_item.EMPTY_2))begin
      RD_EN_2_expected = 1'b1;
      SEL_5_expected   = 1'b1;
    end
  end
  VALTRAIN:begin
    SEL_1_expected       = 2'b00;
    VALTRAIN_EN_expected = ~End_LTSM_expected;
  end
  PerLaneID:begin
    PerLaneID_EN_expected = ~End_LTSM_expected;
    SEL_1_expected        = End_LTSM_expected ? 2'b00 : 2'b10;
    SEL_2_expected        = ~End_LTSM_expected;
  end
  LFSR:begin
    PN_EN_expected = ~End_LTSM_expected;
    Scramble_EN_expected = ~End_LTSM_expected;
    SEL_1_expected = End_LTSM_expected ? 2'b00 : 2'b11;
    if(lfsr_counter == 4096)begin
      Scramble_EN_expected = 1'b0;
      PN_EN_expected = ~End_LTSM_expected;
    end
    else begin
      Scramble_EN_expected = 1'b1;
    end
  end
  ACTIVE:begin
    Scramble_EN_expected = ~End_LTSM_expected && BYTE_MAP_EN_expected;
    BYTE_MAP_EN_expected = ~End_LTSM_expected;
    SEL_1_expected       = End_LTSM_expected ? 2'b00 : 2'b01;
    SEL_2_expected       = 1'b0;
    RD_EN_expected       = 1'b0;
    RD_EN_2_expected     = 1'b0;
  end
  default:begin
    VALTRAIN_EN_expected  = 1'b0;
    BYTE_MAP_EN_expected  = 1'b0;
    PerLaneID_EN_expected = 1'b0; 
    PN_EN_expected        = 1'b0;
    Scramble_EN_expected  = 1'b0;
    SEL_1_expected        = 2'b0;
    SEL_2_expected        = 1'b0;
    SEL_5_expected        = 1'b0;
    RD_EN_expected        = 1'b0;
    RD_EN_2_expected      = 1'b0;
  end
endcase

// end_ltsm logic
if ((seq_item.Done_1) || (seq_item.Done_2) || (seq_item.Done_3)) begin
  done_flag = 1'b1; // End_LTSM is visible in the next cycle
end
else begin
  done_flag = 1'b0;
end

// lfsr counter logic
if (cs == LFSR)begin
  if(lfsr_counter == 4096)
    lfsr_flag = 1'b1; // End_LTSM is visible in the next cycle
  else begin
    lfsr_counter = lfsr_counter + 1;
    lfsr_flag = 1'b0;
  end
end
else begin
  lfsr_counter = 0;
  lfsr_flag = 1'b0;
end

// The RTL clears both counters when its next state is IDLE.
if (ns == IDLE) begin
  lfsr_counter = 0;
  lfsr_flag = 1'b0;
  done_flag = 1'b0;
end

endtask

task check_data(TX_Controller_mon_sequence_item seq_item);

  if ((VALTRAIN_EN_expected    !== seq_item.VALTRAIN_EN) ||
      (BYTE_MAP_EN_expected    !== seq_item.BYTE_MAP_EN) ||
      (PerLaneID_EN_expected   !== seq_item.PerLaneID_EN) ||
      (PN_EN_expected          !== seq_item.PN_EN) ||
      (Scramble_EN_expected    !== seq_item.Scramble_EN) ||
      (SEL_1_expected          !== seq_item.SEL_1) ||
      (SEL_2_expected          !== seq_item.SEL_2) ||
      (SEL_5_expected          !== seq_item.SEL_5) ||
      (End_LTSM_expected       !== seq_item.End_LTSM) ||
      (RD_EN_expected          !== seq_item.RD_EN) ||
      (RD_EN_2_expected        !== seq_item.RD_EN_2)) begin

    $display("time=%t, Inputs: Opcode_Synch=%b, RST_n=%b, Start_LTSM_Synch=%b, Done_1=%b, Done_2=%b, Done_3=%b, EMPTY=%b, EMPTY_2=%b, width_degrade_LTSM_Synch=%b",
    $time,
    seq_item.Opcode_Synch,
    seq_item.RST_n,
    seq_item.Start_LTSM_Synch,
    seq_item.Done_1,
    seq_item.Done_2,
    seq_item.Done_3,
    seq_item.EMPTY,
    seq_item.EMPTY_2,
    seq_item.width_degrade_LTSM_Synch);

    $display("time=%t, VALTRAIN_EN=%b, VALTRAIN_EN_expected=%b, BYTE_MAP_EN=%b, BYTE_MAP_EN_expected=%b, \
    PerLaneID_EN=%b, PerLaneID_EN_expected=%b, PN_EN=%b, PN_EN_expected=%b, Scramble_EN=%b, Scramble_EN_expected=%b, \
    SEL_1=%b, SEL_1_expected=%b, SEL_2=%b, SEL_2_expected=%b, SEL_5=%b, SEL_5_expected=%b, End_LTSM=%b, \
    End_LTSM_expected=%b, RD_EN=%b, RD_EN_expected=%b, RD_EN_2=%b, RD_EN_2_expected=%b",
    $time,
    seq_item.VALTRAIN_EN, VALTRAIN_EN_expected,
    seq_item.BYTE_MAP_EN, BYTE_MAP_EN_expected,
    seq_item.PerLaneID_EN, PerLaneID_EN_expected,
    seq_item.PN_EN, PN_EN_expected,
    seq_item.Scramble_EN, Scramble_EN_expected,
    seq_item.SEL_1, SEL_1_expected,
    seq_item.SEL_2, SEL_2_expected,
    seq_item.SEL_5, SEL_5_expected,
    seq_item.End_LTSM, End_LTSM_expected,
    seq_item.RD_EN, RD_EN_expected,
    seq_item.RD_EN_2, RD_EN_2_expected);

    error_counter++;
  end
  else begin
    correct_counter++;
  end

endtask

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    $display("==================================================");
    $display("    TX Controller SCOREBOARD SUMMARY              ");
    $display("==================================================");
    $display(" Successful Matches : %0d", correct_counter);
    $display(" Mismatches/Errors  : %0d", error_counter);
    $display("==================================================");
  endfunction

endclass

`endif // TX_CONTROLLER_SCOREBOARD_SVH
