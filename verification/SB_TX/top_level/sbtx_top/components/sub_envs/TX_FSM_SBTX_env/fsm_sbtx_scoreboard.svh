`ifndef FSM_SBTX_SCOREBOARD_SVH
`define FSM_SBTX_SCOREBOARD_SVH

class fsm_sbtx_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(fsm_sbtx_scoreboard)

  uvm_analysis_export   #(fsm_sbtx_sequence_item) sb_aexp;
  uvm_analysis_export   #(sbtx_top_sbrx_sbinit_sequence_item) sb_sbrx_aexp;
  uvm_tlm_analysis_fifo #(fsm_sbtx_sequence_item) sb_fifo;
  uvm_tlm_analysis_fifo #(sbtx_top_sbrx_sbinit_sequence_item) sb_sbrx_fifo;

  // counters
  int pass_count;
  int fail_count;
  int total_transactions;

  fsm_sbtx_sequence_item item;
  fsm_sbtx_sequence_item exp_out;

  // ref_model state & bookkeeping variables (Black-Box Spec Golden Model)
  typedef enum logic [2:0] {
    IDLE                = 3'b000,
    PATTERN_OPERATIONAL = 3'b001,
    PATTERN_OFF         = 3'b010,
    PATTERN_DETECTED    = 3'b011,
    SERIALIZE           = 3'b100
  } state_t;

  state_t      cs, ns, prev_cs;
  bit          patt_done;            // 1 once 4x post-detect pattern bring-up completed in current RESET_SBINIT
  bit          patt_detected;        // 1 once Patt_Recev observed during current RESET_SBINIT bring-up
  int unsigned timer_cnt;            // 0 .. TIMER_CYCLES-1 elapsed 1 ms alternation intervals
  int unsigned patt_cnt;             // 0 .. PATTERN_CYCLES-1 completed post-detect 96-UI iterations
  bit          in_idle_gap;          // 1 after alarm_64 until alarm_32 (32-UI low idle gap) 
  bit          early_stop;           // 1 after patt_alarm until alarm_1ms (holds Patt_Gen_En low)
  bit          frame_is_fifo;        // 1 if current SERIALIZE frame was loaded by FIFO_RD (0 = Out_Reset_Mess)
  bit          latched_data_marker;  // Data_Marker_Out sampled on IDLE -> SERIALIZE FIFO_RD load cycle

  function new(string name = "fsm_sbtx_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_aexp = new("sb_aexp", this);
    sb_sbrx_aexp = new("sb_sbrx_aexp", this);
    sb_fifo = new("sb_fifo", this);
    sb_sbrx_fifo = new("sb_sbrx_fifo", this);
    pass_count         = 0;
    fail_count         = 0;
    total_transactions = 0;
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sb_aexp.connect(sb_fifo.analysis_export);
    sb_sbrx_aexp.connect(sb_sbrx_fifo.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    sbtx_top_sbrx_sbinit_sequence_item sbrx_item, sbrx_tmp;
    super.run_phase(phase);

    reset_model();
    exp_out = create_idle_item();
    sbrx_item = null;

    // Discard first item (sampled before first driver NBA takes effect)
    sb_fifo.get(item);
    while (sb_sbrx_fifo.try_get(sbrx_tmp)) sbrx_item = sbrx_tmp;

    forever begin
      sb_fifo.get(item);
      while (sb_sbrx_fifo.try_get(sbrx_tmp)) sbrx_item = sbrx_tmp;
      if (sbrx_item != null) begin
        item.RST_n      = sbrx_item.SB_RST_n;
        item.Patt_Recev = sbrx_item.Pattern_Detected;
      end

      // TX_FSM_SBTX is a 0-cycle Mealy FSM:
      // Phase 1 predicts current-cycle outputs from (current state + current inputs),
      // Phase 2 advances state/flags for the imminent posedge CLK, then check_results compares.
      ref_model(item);
      check_results(item);
    end
  endtask

  // Helper: create an all-zero (idle) expected item
  function fsm_sbtx_sequence_item create_idle_item();
    fsm_sbtx_sequence_item idle;
    idle = fsm_sbtx_sequence_item::type_id::create("idle");
    idle.Start_1ms       = 1'b0;
    idle.Ser_En          = 1'b0;
    idle.Patt_Gen_En     = 1'b0;
    idle.FIFO_RD         = 1'b0;
    idle.Patt_Cycle_Done = 1'b0;
    idle.Out_Reset_Mess  = 1'b0;
    idle.Ser_Done        = 1'b0;
    return idle;
  endfunction

  // Helper: reset all golden model state variables
  function void reset_model();
    cs                  = IDLE;
    ns                  = IDLE;
    prev_cs             = IDLE;
    patt_done           = 1'b0;
    patt_detected       = 1'b0;
    timer_cnt           = 0;
    patt_cnt            = 0;
    in_idle_gap         = 1'b0;
    early_stop          = 1'b0;
    frame_is_fifo       = 1'b0;
    latched_data_marker = 1'b0;
  endfunction

  // Two-Phase Mealy Reference Model (Spec-Compliant Black-Box Contract)
  function void ref_model(fsm_sbtx_sequence_item t);
    prev_cs = cs;

    // Async Reset Check: immediately clears all state and drives all 7 outputs to 0
    if (!t.RST_n) begin
      reset_model();
      exp_out = create_idle_item();
      return;
    end

    // =========================================================================
    // output logic
    // =========================================================================
    exp_out = create_idle_item();

    case (cs)
      IDLE: begin
        case (t.OPCODE)
          OPCODE_RESET: begin
            // In RESET (3'b000): stay quiescent (all 7 outputs remain 0; ignore Send_Pattern & FIFO)
          end

          OPCODE_SBINIT: begin
            if (patt_done) begin
              // Post-pattern priority in SBINIT: Send_Pattern preempts Empty_Flag
              // to send out_of_reset message
              if (t.Send_Pattern)
                // timeout after 8 ms here is handled by the LTSM as there isn't an input
                // on the DUT indicating that out-of-reset was received by SB_RX
                exp_out.Out_Reset_Mess = 1'b1;
              // to send any sideband message in FIFO, if available after finishing
              // the sbinit sequence (SBINIT_DONE_REQ & SBINIT_DONE_ACK handshake)
              else if (!t.Empty_Flag)
                exp_out.FIFO_RD        = 1'b1;
            end
          end

          default: begin
            // All post-SBINIT LTSM states (MBINIT..TRAINERROR) are treated identically:
            // ignore Send_Pattern and drain FIFO whenever Empty_Flag == 0
            if (!t.Empty_Flag)
              exp_out.FIFO_RD = 1'b1;
          end
        endcase
      end

      PATTERN_OPERATIONAL: begin
        exp_out.Start_1ms = 1'b1;
        // in_idle_gap is set by alarm_64 and cleared by alarm_32
        // early_stop is set by patt_alarm and cleared by alarm_1ms
        // the sources are included because phase 1 is executed before 
        // phase 2 updates the state variables on the imminent posedge CLK
        if (in_idle_gap || t.alarm_64 || early_stop || t.patt_alarm)
          exp_out.Patt_Gen_En = 1'b0;
        else
          exp_out.Patt_Gen_En = 1'b1;
      end

      PATTERN_OFF: begin
        exp_out.Start_1ms   = 1'b1;
        exp_out.Patt_Gen_En = 1'b0;
      end

      PATTERN_DETECTED: begin
        exp_out.Start_1ms = 1'b0;
        if (in_idle_gap || t.alarm_64)
          exp_out.Patt_Gen_En = 1'b0;
        else
          exp_out.Patt_Gen_En = 1'b1;

        // pattern_cycles = 4 
        // so if the alarm ran 3 times before then the next alarm 
        // will be the 4th time and the patt_cycle_done will be asserted
        if (t.alarm_32 && (patt_cnt == PATTERN_CYCLES - 1))
          exp_out.Patt_Cycle_Done = 1'b1;
      end

      SERIALIZE: begin
        if (in_idle_gap || t.alarm_64)
          exp_out.Ser_En = 1'b0;
        else
          exp_out.Ser_En = 1'b1;

        // Spec Trap #3 & #6: gate Ser_Done on latched FIFO frame source & Data_Marker_Out,
        // NOT on live Send_Pattern (immune to mid-frame Send_Pattern drop & CDC skew).
        if (t.alarm_32 && frame_is_fifo && !latched_data_marker)
          exp_out.Ser_Done = 1'b1;
      end

      default: begin
        exp_out = create_idle_item();
      end
    endcase

    // =========================================================================
    // Phase 2: State & Bookkeeping Advance (imminent posedge CLK update)
    // =========================================================================
    ns = cs;

    case (cs)
      IDLE: begin
        case (t.OPCODE)
          OPCODE_RESET: begin
            ns = IDLE;
          end

          OPCODE_SBINIT: begin
            if (patt_done) begin
              if (t.Send_Pattern) begin
                ns                  = SERIALIZE;
                frame_is_fifo       = 1'b0;
                latched_data_marker = 1'b0;
                in_idle_gap         = 1'b0;
              end else if (!t.Empty_Flag) begin
                ns                  = SERIALIZE;
                frame_is_fifo       = 1'b1;
                latched_data_marker = t.Data_Marker_Out;
                in_idle_gap         = 1'b0;
              end else begin
                ns = IDLE;
              end
            end else begin
              if (t.Patt_Recev)
                patt_detected = 1'b1;

              if (t.Send_Pattern) begin
                if (t.Patt_Recev || patt_detected) begin
                  // Immediate Detection Shortcut (Spec 5.2 #1)
                  ns            = PATTERN_DETECTED;
                  patt_detected = 1'b1;
                  timer_cnt     = 0;
                  patt_cnt      = 0;
                  in_idle_gap   = 1'b0;
                  early_stop    = 1'b0;
                end else begin
                  ns          = PATTERN_OPERATIONAL;
                  timer_cnt   = 0;
                  in_idle_gap = 1'b0;
                  early_stop  = 1'b0;
                end
              end else begin
                ns = IDLE;
              end
            end
          end

          default: begin
            if (!t.Empty_Flag) begin
              ns                  = SERIALIZE;
              frame_is_fifo       = 1'b1;
              latched_data_marker = t.Data_Marker_Out;
              in_idle_gap         = 1'b0;
            end else begin
              ns = IDLE;
            end
          end
        endcase
      end

      PATTERN_OPERATIONAL: begin
        if (t.Patt_Recev)
          patt_detected = 1'b1;

        if (t.alarm_1ms) begin
          ns          = PATTERN_OFF;
          in_idle_gap = 1'b0;
          early_stop  = 1'b0;
          // to detect the 8ms timeout  
          timer_cnt   = (timer_cnt == TIMER_CYCLES - 1) ? 0 : (timer_cnt + 1);
        end else begin
          if (t.patt_alarm)
            early_stop = 1'b1;
          
          // to handle the 32-UI low idle gap
          if (t.alarm_32)
            in_idle_gap = 1'b0;
          else if (t.alarm_64)
            in_idle_gap = 1'b1;

          // Spec Trap #4: check live Patt_Recev || patt_detected on simultaneous alarm_32
          // Spec Trap #2: reset timer_cnt whenever leaving the 1 ms alternation loop

          // it should finish sending the current first 64 UI pattern even if the pattern 
          // is detected in the middle of the first 64 UI pattern
          if (t.alarm_32 && (t.Patt_Recev || patt_detected)) begin
            ns            = PATTERN_DETECTED;
            patt_detected = 1'b1;
            timer_cnt     = 0;
            patt_cnt      = 0;
            in_idle_gap   = 1'b0;
            early_stop    = 1'b0;
          end else begin
            ns = PATTERN_OPERATIONAL;
          end
        end
      end

      PATTERN_OFF: begin
        if (t.Patt_Recev || patt_detected) begin
          // UCIe 4.5.3.2 Step 5 / Spec Trap #5: no active pattern is in flight during
          // Pattern_Off, so jump directly to Pattern_Detected as soon as Patt_Recev asserts.
          ns            = PATTERN_DETECTED;
          patt_detected = 1'b1;
          timer_cnt     = 0;
          patt_cnt      = 0;
          in_idle_gap   = 1'b0;
          early_stop    = 1'b0;
        end else if (t.alarm_1ms) begin
          in_idle_gap = 1'b0;
          early_stop  = 1'b0;

          if (timer_cnt == TIMER_CYCLES - 1) begin
            // return to IDLE if no pattern detected after 8ms
            timer_cnt = 0;
            ns        = IDLE;
          end else begin
            timer_cnt = timer_cnt + 1;
            ns        = PATTERN_OPERATIONAL;
          end
        end else begin
          ns = PATTERN_OFF;
        end
      end

      PATTERN_DETECTED: begin
        if (t.Patt_Recev)
          patt_detected = 1'b1;

        if (t.alarm_32)
          in_idle_gap = 1'b0;
        else if (t.alarm_64)
          in_idle_gap = 1'b1;

        if (t.alarm_32) begin
          if (patt_cnt == PATTERN_CYCLES - 1) begin
            ns        = IDLE;
            patt_cnt  = 0;
            patt_done = 1'b1;
          end else begin
            ns       = PATTERN_DETECTED;
            patt_cnt = patt_cnt + 1;
          end
        end else begin
          ns = PATTERN_DETECTED;
        end
      end

      SERIALIZE: begin
        if (t.alarm_32) begin
          ns                  = IDLE;
          in_idle_gap         = 1'b0;
          frame_is_fifo       = 1'b0;
          latched_data_marker = 1'b0;
        end else begin
          if (t.alarm_64)
            in_idle_gap = 1'b1;
          ns = SERIALIZE;
        end
      end

      default: begin
        ns = IDLE;
      end
    endcase

    // Spec Trap #1 & #2: leaving SBINIT (to RESET or MBINIT..TRAINERROR) clears pattern
    // bring-up history & timer_cnt so a subsequent soft re-bring-up starts fresh.
    if (t.OPCODE != OPCODE_SBINIT) begin
      patt_done     = 1'b0;
      patt_detected = 1'b0;
      timer_cnt     = 0;
    end

    cs = ns;
  endfunction

  function void check_results(fsm_sbtx_sequence_item t);
    total_transactions++;

    if (t.Start_1ms       !== exp_out.Start_1ms       ||
        t.Ser_En          !== exp_out.Ser_En          ||
        t.Patt_Gen_En     !== exp_out.Patt_Gen_En     ||
        t.FIFO_RD         !== exp_out.FIFO_RD         ||
        t.Patt_Cycle_Done !== exp_out.Patt_Cycle_Done ||
        t.Out_Reset_Mess  !== exp_out.Out_Reset_Mess  ||
        t.Ser_Done        !== exp_out.Ser_Done) begin
      fail_count++;
      `uvm_error("SB_MISMATCH", $sformatf(
        "Cycle %0d mismatch [State=%s] (RST_n=%0b OPCODE=3'b%03b Send_Patt=%0b Patt_Recv=%0b Empty=%0b DataMkr=%0b a64=%0b a32=%0b a1ms=%0b p_alm=%0b)\n  Expected -> Start_1ms:%0b Ser_En:%0b Patt_Gen_En:%0b FIFO_RD:%0b Patt_Cycle_Done:%0b Out_Reset_Mess:%0b Ser_Done:%0b\n  Actual   -> Start_1ms:%0b Ser_En:%0b Patt_Gen_En:%0b FIFO_RD:%0b Patt_Cycle_Done:%0b Out_Reset_Mess:%0b Ser_Done:%0b",
        total_transactions, prev_cs.name(),
        t.RST_n, t.OPCODE, t.Send_Pattern, t.Patt_Recev,
        t.Empty_Flag, t.Data_Marker_Out,
        t.alarm_64, t.alarm_32, t.alarm_1ms, t.patt_alarm,
        exp_out.Start_1ms, exp_out.Ser_En, exp_out.Patt_Gen_En,
        exp_out.FIFO_RD, exp_out.Patt_Cycle_Done, exp_out.Out_Reset_Mess, exp_out.Ser_Done,
        t.Start_1ms, t.Ser_En, t.Patt_Gen_En,
        t.FIFO_RD, t.Patt_Cycle_Done, t.Out_Reset_Mess, t.Ser_Done
      ))
    end else begin
      pass_count++;
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB_REPORT", "--------------------------------------------------", UVM_NONE)
    `uvm_info("SB_REPORT", $sformatf("Scoreboard Statistics:"), UVM_NONE)
    `uvm_info("SB_REPORT", $sformatf("Total Transactions Checked: %0d", total_transactions), UVM_NONE)
    `uvm_info("SB_REPORT", $sformatf("Matches: %0d", pass_count), UVM_NONE)
    `uvm_info("SB_REPORT", $sformatf("Mismatches: %0d", fail_count), UVM_NONE)
    `uvm_info("SB_REPORT", "--------------------------------------------------", UVM_NONE)

    if (fail_count > 0) begin
      `uvm_error("SB_FAIL", "Scoreboard detected mismatches during simulation.")
    end
  endfunction
endclass

`endif // FSM_SBTX_SCOREBOARD_SVH