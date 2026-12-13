`ifndef BYTE_MAPPER_SCOREBOARD_SVH
`define BYTE_MAPPER_SCOREBOARD_SVH

class Byte_Mapper_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(Byte_Mapper_scoreboard)
  uvm_analysis_export#(Byte_Mapper_sequence_item) sb_aexp;
  uvm_tlm_analysis_fifo#(Byte_Mapper_sequence_item) sb_fifo;

  Byte_Mapper_sequence_item item, first_item, prev_item;

  logic [7:0]   Lanes_ref [15:0] = '{16{8'h0}};
  logic [7:0]   Valid_ref = 8'h00;
  logic         VLD_SER_EN_ref = 1'b0;
  logic         LANE_SER_EN_ref = 1'b0;
  logic         Done_2_ref = 1'b0;


  logic [63:0] [7:0] data;
  logic [63:0] [7:0] data_reg;

  logic [1:0] width_degrade;

  int pass_count = 0, fail_count = 0;
  bit has_first = 0, have_prev = 0;
  int num_cycles = 0;
  int counter = 'd7;

  bit flag = 0, flag_2 = 0;

  function new(string name = "Byte_Mapper_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_aexp = new("sb_aexp", this);
    sb_fifo = new("sb_fifo", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sb_aexp.connect(sb_fifo.analysis_export);
  endfunction

// 64 bytes, 16 lanes --> 4 cycles + 1 initial sampling
// 64 bytes, 8 lanes --> 8 cycles + 1 initial sampling
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    sb_fifo.get(item); // drop first cycle

    // first_item = Byte_Mapper_sequence_item::type_id::create("first_item");
    prev_item = Byte_Mapper_sequence_item::type_id::create("prev_item");

    forever begin
      sb_fifo.get(item); // first input cycle

      if (have_prev) begin
        reference();
        check_item();
      end

      prev_item.copy(item);
      have_prev = 1'b1;
    end
  endtask

  task reference();
    // all cleared
    if(prev_item.BYTE_MAP_EN) begin
      if (counter == 'd7) begin
        counter--;
        if (!flag_2) begin
            if (!has_first) begin
              data = prev_item.lp_data_Synch;
              width_degrade = prev_item.width_degrade_LTSM_Synch;
              has_first = 1'b1;
              num_cycles = 64;
            end
          else begin
            
          end
        // lower 8 lanes
          if(width_degrade === 2'b00) begin
            Lanes_ref[15:0] = '{default: 8'b0};
            Valid_ref = 8'h00;
            VLD_SER_EN_ref = 1'b0;
            LANE_SER_EN_ref = 1'b0;
            Done_2_ref = 1'b0;
            flag_2 = 1'b0;
            flag = 1'b0;
            has_first = 0;
          end
          else if(width_degrade === 2'b01) begin
            Lanes_ref[15:8] = '{default: 8'b0};
            Lanes_ref[7:0] = {>>{data[7:0]}};
            Valid_ref = 8'h0F;
            VLD_SER_EN_ref = 1'b1;
            LANE_SER_EN_ref = 1'b1;
            data = data >> 'd64;
            num_cycles-= 8;

            if (num_cycles <= 0) Done_2_ref = 1'b1;
            else Done_2_ref = 1'b0;  

          end
          // upper 8 lanes
          else if(width_degrade === 2'b10) begin
            Lanes_ref[7:0] = '{default: 8'b0};
            Lanes_ref[15:8] = {>>{data[7:0]}};
            Valid_ref = 8'h0F;
            VLD_SER_EN_ref = 1'b1;
            LANE_SER_EN_ref = 1'b1;
            data = data >> 'd64;
            num_cycles-= 8;

            // if (num_cycles <= 0) Done_2_ref = 1'b1;
            // else Done_2_ref = 1'b0;  

          end
          // full width
          else if(width_degrade === 2'b11) begin
            Lanes_ref[15:0] = {>>{data[15:0]}};
            Valid_ref = 8'h0F;
            VLD_SER_EN_ref = 1'b1;
            LANE_SER_EN_ref = 1'b1;
            data = data >> 'd128;
            num_cycles-= 16;
          end
        end
        else begin
          Lanes_ref[15:0] = '{default: 8'b0};
          Valid_ref = 8'h00;
          VLD_SER_EN_ref = 1'b0;
          LANE_SER_EN_ref = 1'b0;
        end
        Done_2_ref = 1'b0;
      end
      else begin
        flag = 1'b1;
        if (counter <= 0) begin
          counter = 'd7;
          flag = 1'b0;


          if (num_cycles <=0 && has_first) begin
            flag_2 = 1'b1;
            has_first = 0;
            Done_2_ref = 1'b1;
          end 

        end
        else counter--;
      end
    end
    else begin
      Lanes_ref[15:0] = '{default: 8'b0};
      Valid_ref = 8'h00;
      VLD_SER_EN_ref = 1'b0;
      LANE_SER_EN_ref = 1'b0;
      Done_2_ref = 1'b0;
      flag = 1'b0;
      flag_2 = 1'b0;
      has_first = 1'b0;
      counter = 'd7;
    end
  endtask

  task check_item();
    if(prev_item.BYTE_MAP_EN === 1'b0) begin
      if({>>{item.Lanes}} !== 128'h0 || item.Valid !== 8'b00 || item.VLD_SER_EN !== 1'b0 || item.LANE_SER_EN !== 1'b0 || item.Done_2 !== 1'b0) begin
        print_tr(item);
        `uvm_error("BYTE_MAPPER_SB", $sformatf("%sOutputs not cleared, item.Valid = %b, item.lp_data_Synch = %h, item.VLD_SER_EN = %b, item.LANE_SER_EN = %b%s", `COLOR_RED, item.Valid, item.lp_data_Synch, item.VLD_SER_EN, item.LANE_SER_EN, `COLOR_RESET))
        fail_count++;
      end
      else begin
        `uvm_info("BYTE_MAPPER_SB", $sformatf("%sOutputs cleared%s",`COLOR_GREEN, `COLOR_RESET), UVM_MEDIUM)
        pass_count++;
      end
    end
    else begin
      if (Lanes_ref !== item.Lanes) begin
        print_tr(item);
        for(int i = 0; i < 16; i++) begin
          if(Lanes_ref[i] !== item.Lanes[i]) begin
            `uvm_error("BYTE_MAPPER_SB", $sformatf("%sLanes_ref[%0d] = %h, item.Lanes[%0d] = %h%s", `COLOR_RED, i, Lanes_ref[i], i, item.Lanes[i], `COLOR_RESET))
          end
        end
        fail_count++;
      end
      else if(Valid_ref !== item.Valid) begin
        print_tr(item);
        `uvm_error("BYTE_MAPPER_SB", $sformatf("%sValid_ref = %b, item.Valid = %b%s", `COLOR_RED, Valid_ref, item.Valid, `COLOR_RESET))
        fail_count++;
      end
      else if(VLD_SER_EN_ref !== item.VLD_SER_EN) begin
        print_tr(item);
        `uvm_error("BYTE_MAPPER_SB", $sformatf("%sVLD_SER_EN_ref = %b, item.VLD_SER_EN = %b%s", `COLOR_RED, VLD_SER_EN_ref, item.VLD_SER_EN, `COLOR_RESET))
        fail_count++;
      end
      else if(LANE_SER_EN_ref !== item.LANE_SER_EN) begin
        print_tr(item);
        `uvm_error("BYTE_MAPPER_SB", $sformatf("%sLANE_SER_EN_ref = %b, item.LANE_SER_EN = %b%s", `COLOR_RED, LANE_SER_EN_ref, item.LANE_SER_EN, `COLOR_RESET))
        fail_count++;
      end
      else begin
        `uvm_info("BYTE_MAPPER_SB", $sformatf("%sTest Passed%s",`COLOR_GREEN, `COLOR_RESET), UVM_MEDIUM)
        pass_count++;
      end
    end

    check_done_2();
  endtask

  task check_done_2();
    if(item.Done_2 !== Done_2_ref)
      `uvm_error("BYTE_MAPPER_SB", $sformatf("%sDone_2_ref = %b, item.Done_2 = %b%s", `COLOR_RED, Done_2_ref, item.Done_2, `COLOR_RESET))
    else
      `uvm_info("BYTE_MAPPER_SB", $sformatf("%sDone_2_ref = %b, item.Done_2 = %b%s",`COLOR_GREEN, Done_2_ref, item.Done_2, `COLOR_RESET), UVM_MEDIUM)
      pass_count++;
  endtask

  function void print_tr(Byte_Mapper_sequence_item item);
    $display("=====================Transaction===================");
    $display("time: %0t", $time);
    $display("item.BYTE_MAP_EN = %0b", item.BYTE_MAP_EN);
    $display("prev_item.BYTE_MAP_EN = %0b", prev_item.BYTE_MAP_EN);
    $display("prev_item.width_degrade_LTSM_Synch = %0b", prev_item.width_degrade_LTSM_Synch);
    $display("item.width_degrade_LTSM_Synch = %0b", item.width_degrade_LTSM_Synch);
    $display("Latched_data = %h", data);
    $display("item.lp_data_Synch = %h", item.lp_data_Synch);
    $display("num_cycles = %0d", num_cycles);

    $display("item.Valid = %b", item.Valid);
    // $display("item.Lanes = %p", item.Lanes);
    foreach(item.Lanes[i]) begin
      $display("item.Lanes[%0d] = %h", i, item.Lanes[i]);
    end
    $display("item.VLD_SER_EN = %b", item.VLD_SER_EN);
    $display("item.LANE_SER_EN = %b", item.LANE_SER_EN);
    $display("item.Done_2 = %b", item.Done_2);
    $display("===================================================");
  endfunction

  function void report_phase(uvm_phase phase);
    $display("==================================================");
    $display("           BYTE MAPPER SCOREBOARD SUMMARY         ");
    $display("==================================================");
    $display(" Successful Matches : %0d", pass_count);
    $display(" Mismatches/Errors  : %0d", fail_count);
    $display("==================================================");
    if(fail_count > 0 || pass_count == 0) begin
      `uvm_error("BYTE_MAPPER_SB", "Test Failed")
    end
    else begin
      `uvm_info("BYTE_MAPPER_SB", "Test Passed", UVM_LOW)
    end
  endfunction
endclass

`endif // BYTE_MAPPER_SCOREBOARD_SVH
