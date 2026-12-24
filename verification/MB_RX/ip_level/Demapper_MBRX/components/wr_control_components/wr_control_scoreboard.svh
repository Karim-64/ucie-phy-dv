
`ifndef WR_CONTROL_SCOREBOARD_SVH
`define WR_CONTROL_SCOREBOARD_SVH

class wr_control_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(wr_control_scoreboard)

  uvm_analysis_export #(wr_control_sequence_item) sb_aexp;
  uvm_tlm_analysis_fifo #(wr_control_sequence_item) sb_fifo;

  wr_control_sequence_item item;

  int pass_count  = 0;
  int error_count = 0;

  // ---------------------------------------------------------
  // Reference model inputs
  // ---------------------------------------------------------

  bit ref_rst_n;
  bit [W_D_SIZE-1:0] ref_Ip_Bytes;
  bit ref_EN;
  bit ref_Deser_Done;
  bit [WIDTH_DEGRADE_LENGTH-1:0] ref_Width_Degrade;
  bit ref_Width_Degrade_Update;

  // ---------------------------------------------------------
  // Expected outputs
  // ---------------------------------------------------------

  bit [W_D_SIZE-1:0] exp_WR_DATA;
  bit exp_WR_EN;

  // ---------------------------------------------------------
  // Internal reference model signals
  // ---------------------------------------------------------

  bit [63:0] ref_back_reg;

  bit [2:0] ref_frame_count;

  bit ref_processing_test;

  bit [WIDTH_DEGRADE_LENGTH-1:0] wd_model;

  typedef enum bit {
    First_Frame  = 1'b0,
    Second_Frame = 1'b1
  } ref_state_t;

  ref_state_t ref_state;

  // ---------------------------------------------------------
  // Constructor
  // ---------------------------------------------------------

  function new(string name = "wr_control_scoreboard",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // ---------------------------------------------------------
  // Build phase
  // ---------------------------------------------------------

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    sb_aexp = new("sb_aexp", this);
    sb_fifo = new("sb_fifo", this);
  endfunction

  // ---------------------------------------------------------
  // Connect phase
  // ---------------------------------------------------------

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    sb_aexp.connect(sb_fifo.analysis_export);
  endfunction

  // ---------------------------------------------------------
  // Run phase
  // ---------------------------------------------------------

  task run_phase(uvm_phase phase);
    super.run_phase(phase);

    // Skip the first item
    sb_fifo.get(item);

    forever begin
      sb_fifo.get(item);

      if (item.R_RST_n == 1'b0) begin
        ref_model(item);
        check_values(item);
      end
      else begin
        check_values(item);
        ref_model(item);
      end
    end
  endtask

  // ---------------------------------------------------------
  // Reference Model
  // ---------------------------------------------------------

  task ref_model(wr_control_sequence_item item);

    bit [WIDTH_DEGRADE_LENGTH-1:0] old_wd;
    bit [2:0] old_frame_count;

    bit [63:0] old_back_reg;

    ref_state_t old_state;

    get_values(item);

    // -------------------------------------------------------
    // Reset
    // -------------------------------------------------------

    if (!ref_rst_n) begin

      exp_WR_EN           = 1'b0;
      exp_WR_DATA         = '0;

      ref_back_reg        = '0;
      ref_frame_count     = '0;
      ref_processing_test = 1'b0;

      wd_model            = 3'b011;

      ref_state           = First_Frame;

    end

    else begin

      // Save old values to model RTL nonblocking assignments
      old_wd          = wd_model;
      old_frame_count = ref_frame_count;
      old_back_reg    = ref_back_reg;
      old_state       = ref_state;

      // -----------------------------------------------------
      // 1. Outputs and back_reg
      // -----------------------------------------------------

      if (old_state == First_Frame) begin

        exp_WR_EN    = 1'b0;
        ref_back_reg = '0;

        if (ref_EN && ref_Deser_Done) begin

          if (old_wd == 3'b001) begin
            ref_back_reg = ref_Ip_Bytes[63:0];
          end

          else if (old_wd == 3'b010) begin
            ref_back_reg = ref_Ip_Bytes[127:64];
          end

          else if (old_wd == 3'b011) begin
            exp_WR_EN   = 1'b1;
            exp_WR_DATA = ref_Ip_Bytes;
          end

        end
      end

      else if (old_state == Second_Frame) begin

        if (ref_EN && ref_Deser_Done) begin

          exp_WR_EN = 1'b1;

          if (old_wd == 3'b001) begin
            exp_WR_DATA = {
              ref_Ip_Bytes[63:0],
              old_back_reg
            };
          end

          else begin
            exp_WR_DATA = {
              ref_Ip_Bytes[127:64],
              old_back_reg
            };
          end

        end
      end

      // -----------------------------------------------------
      // 2. Frame counter
      // -----------------------------------------------------

      if (ref_EN && ref_Deser_Done) begin

        if (old_wd == 3'b011) begin

          if (old_frame_count == 3'd3)
            ref_frame_count = 3'd0;

          else
            ref_frame_count = old_frame_count + 1'b1;

        end

        else if (old_wd == 3'b010 || old_wd == 3'b001) begin

          if (old_frame_count == 3'd7)
            ref_frame_count = 3'd0;

          else
            ref_frame_count = old_frame_count + 1'b1;

        end

      end

      // -----------------------------------------------------
      // 3. processing_test
      // -----------------------------------------------------

      ref_processing_test = (ref_frame_count != 0);

      // -----------------------------------------------------
      // 4. FSM state transition
      // -----------------------------------------------------

      if (ref_EN && ref_Deser_Done) begin

        if (old_state == First_Frame) begin

          if (old_wd == 3'b001 || old_wd == 3'b010)
            ref_state = Second_Frame;

          else
            ref_state = First_Frame;

        end

        else if (old_state == Second_Frame) begin

          ref_state = First_Frame;

        end

      end

      // -----------------------------------------------------
      // 5. Width degrade register
      // -----------------------------------------------------

      // Same condition and old processing_test value as RTL
      if (ref_Width_Degrade_Update &&
          (old_frame_count == 3'd0)) begin

        wd_model = ref_Width_Degrade;

      end

    end

  endtask

  // ---------------------------------------------------------
  // Get sampled inputs
  // ---------------------------------------------------------

  task get_values(wr_control_sequence_item item);

    ref_rst_n                = item.R_RST_n;
    ref_Ip_Bytes             = item.Ip_Bytes;
    ref_EN                   = item.EN;
    ref_Deser_Done           = item.Deser_Done;
    ref_Width_Degrade        = item.Width_Degrade;
    ref_Width_Degrade_Update = item.Width_Degrade_Update;

  endtask

  // ---------------------------------------------------------
  // Check outputs
  // ---------------------------------------------------------

  task check_values(wr_control_sequence_item item);

    if ((item.WR_EN !== exp_WR_EN) ||
        (item.WR_DATA !== exp_WR_DATA)) begin

      `uvm_error("WR_CONTROL_SCOREBOARD",
        $sformatf(
          "Expected WR_EN: %0b, Got: %0b || Expected WR_DATA: %0h, Got: %0h",
          exp_WR_EN,
          item.WR_EN,
          exp_WR_DATA,
          item.WR_DATA
        )
      )

      error_count++;

    end
    else begin
      pass_count++;
    end

  endtask

  // ---------------------------------------------------------
  // Report phase
  // ---------------------------------------------------------

  function void report_phase(uvm_phase phase);

    super.report_phase(phase);

    `uvm_info(get_type_name(),
      "==================================================", UVM_NONE)

    `uvm_info(get_type_name(),
      "             MB_RX WR_CONTROL SCOREBOARD REPORT   ", UVM_NONE)

    `uvm_info(get_type_name(),
      "==================================================", UVM_NONE)

    `uvm_info(get_type_name(),
      $sformatf(" Total Successful Comparisons : %0d", pass_count), UVM_NONE)

    `uvm_info(get_type_name(),
      $sformatf(" Total Errors                 : %0d", error_count), UVM_NONE)

    `uvm_info(get_type_name(),
      "==================================================", UVM_NONE)

  endfunction

endclass

`endif // WR_CONTROL_SCOREBOARD_SVH
