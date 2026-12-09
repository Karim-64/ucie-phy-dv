`ifndef FSM_SBTX_BASE_SEQUENCE_SVH
`define FSM_SBTX_BASE_SEQUENCE_SVH

class fsm_sbtx_base_sequence extends uvm_sequence #(fsm_sbtx_sequence_item);
  `uvm_object_utils(fsm_sbtx_base_sequence)
  `uvm_declare_p_sequencer(fsm_sbtx_sequencer)

  // Scaled 1ms timer period matching tb_top Timer_ms_SBTX (800_000_000 / 1_000_000)
  localparam int unsigned T1MS_CYCLES      = 800;
  localparam int unsigned PATT_ALARM_DELTA = 31; // (COUNT_MAX-1) - (COUNT_MAX-32)

  virtual fsm_sbtx_if#() vif;

  function new(string name = "fsm_sbtx_base_sequence");
    super.new(name);
  endfunction

  protected function void ensure_vif();
    if (vif == null) begin
      fsm_sbtx_drv_mon_cfg_obj drv_mon_cfg;
      if (!uvm_config_db#(fsm_sbtx_drv_mon_cfg_obj)::get(m_sequencer, "", "cfg", drv_mon_cfg))
        `uvm_fatal(get_type_name(), "fsm_sbtx_drv_mon_cfg_obj not found in config_db")
      vif = drv_mon_cfg.fsm_sbtx_vif;
    end
  endfunction

  virtual task pre_body();
    ensure_vif();
  endtask

  // Drive a single clock cycle of controller + FIFO BFM write pins
  virtual task drive_cycle(
    logic       rst_n,
    logic [2:0] opcode,
    logic       send_pattern,
    logic       patt_recev,
    logic       fifo_wr        = 1'b0,
    logic       data_marker_in = 1'b0
  );
    fsm_sbtx_sequence_item req;
    ensure_vif();
    req = fsm_sbtx_sequence_item::type_id::create("req");
    start_item(req);
    req.RST_n          = rst_n;
    req.OPCODE         = opcode;
    req.Send_Pattern   = send_pattern;
    req.Patt_Recev     = patt_recev;
    req.fifo_wr        = fifo_wr;
    req.data_marker_in = data_marker_in;
    finish_item(req);
    p_sequencer.seqr_aport.write(req);
  endtask

  // Hold constant control pins for n clock cycles (1 item driven, then hold on drv_cb)
  virtual task drive_cycles(
    int unsigned n,
    logic        rst_n,
    logic [2:0]  opcode,
    logic        send_pattern,
    logic        patt_recev
  );
    if (n == 0) return;
    drive_cycle(rst_n, opcode, send_pattern, patt_recev, 1'b0, 1'b0);
    repeat (n - 1) @(vif.drv_cb);
  endtask

  // Assert asynchronous active-low reset for n cycles (1 item driven, then hold on drv_cb)
  virtual task send_reset(
    int unsigned n              = 4,
    logic [2:0]  opcode         = OPCODE_RESET,
    logic        send_pattern   = 1'b0,
    logic        patt_recev     = 1'b0,
    logic        fifo_wr        = 1'b0,
    logic        data_marker_in = 1'b0
  );
    if (n == 0) return;
    drive_cycle(1'b0, opcode, send_pattern, patt_recev, fifo_wr, data_marker_in);
    repeat (n - 1) @(vif.drv_cb);
  endtask

  // Push one 64-bit word descriptor into fifo_bfm (1 cycle of fifo_wr=1)
  virtual task push_fifo_word(
    logic       data_marker,
    logic [2:0] opcode,
    logic       send_pattern = 1'b0,
    logic       patt_recev   = 1'b0
  );
    drive_cycle(1'b1, opcode, send_pattern, patt_recev, 1'b1, data_marker);
  endtask

  // Push a single-phase message (Data_Marker_Out = 0)
  virtual task push_1phase_msg(
    logic [2:0] opcode,
    logic       send_pattern = 1'b0,
    logic       patt_recev   = 1'b0
  );
    push_fifo_word(1'b0, opcode, send_pattern, patt_recev);
  endtask

  // Push a 2-phase message (header dm=1, then data dm=0).
  virtual task push_2phase_msg(
    logic [2:0]  opcode,
    int unsigned bubble_cycles = 0,
    logic        send_pattern  = 1'b0,
    logic        patt_recev    = 1'b0
  );
    push_fifo_word(1'b1, opcode, send_pattern, patt_recev);
    if (bubble_cycles == 0) begin
      push_fifo_word(1'b0, opcode, send_pattern, patt_recev);
    end else begin
      wait_for_alarm_32(opcode, send_pattern, patt_recev, 300);
      drive_cycles(bubble_cycles, 1'b1, opcode, send_pattern, patt_recev);
      push_fifo_word(1'b0, opcode, send_pattern, patt_recev);
    end
  endtask

  // Drive once (clearing fifo_wr=0) and hold until Patt_Cycle_Done == 1
  virtual task wait_for_patt_cycle_done(
    logic [2:0]  opcode       = OPCODE_SBINIT,
    logic        send_pattern = 1'b1,
    logic        patt_recev   = 1'b0,
    int unsigned max_cycles   = 2000
  );
    int unsigned cnt = 1;
    drive_cycle(1'b1, opcode, send_pattern, patt_recev, 1'b0, 1'b0);
    if (vif.drv_cb.Patt_Cycle_Done === 1'b1) return;

    while (cnt < max_cycles) begin
      @(vif.drv_cb);
      cnt++;
      if (vif.drv_cb.Patt_Cycle_Done === 1'b1)
        return;
    end
    `uvm_warning(get_type_name(), $sformatf("wait_for_patt_cycle_done timed out after %0d cycles", max_cycles))
  endtask

  // Drive once and hold until alarm_64 == 1
  virtual task wait_for_alarm_64(
    logic [2:0]  opcode,
    logic        send_pattern,
    logic        patt_recev,
    int unsigned max_cycles = 500
  );
    int unsigned cnt = 1;
    drive_cycle(1'b1, opcode, send_pattern, patt_recev, 1'b0, 1'b0);
    if (vif.drv_cb.alarm_64 === 1'b1) return;

    while (cnt < max_cycles) begin
      @(vif.drv_cb);
      cnt++;
      if (vif.drv_cb.alarm_64 === 1'b1)
        return;
    end
    `uvm_warning(get_type_name(), $sformatf("wait_for_alarm_64 timed out after %0d cycles", max_cycles))
  endtask

  // Drive once and hold until alarm_32 == 1
  virtual task wait_for_alarm_32(
    logic [2:0]  opcode,
    logic        send_pattern,
    logic        patt_recev,
    int unsigned max_cycles = 500
  );
    int unsigned cnt = 1;
    drive_cycle(1'b1, opcode, send_pattern, patt_recev, 1'b0, 1'b0);
    if (vif.drv_cb.alarm_32 === 1'b1) return;

    while (cnt < max_cycles) begin
      @(vif.drv_cb);
      cnt++;
      if (vif.drv_cb.alarm_32 === 1'b1)
        return;
    end
    `uvm_warning(get_type_name(), $sformatf("wait_for_alarm_32 timed out after %0d cycles", max_cycles))
  endtask

  // Drive once and hold until patt_alarm == 1
  virtual task wait_for_patt_alarm(
    logic [2:0]  opcode,
    logic        send_pattern,
    logic        patt_recev,
    int unsigned max_cycles = 2000
  );
    int unsigned cnt = 1;
    drive_cycle(1'b1, opcode, send_pattern, patt_recev, 1'b0, 1'b0);
    if (vif.drv_cb.patt_alarm === 1'b1) return;

    while (cnt < max_cycles) begin
      @(vif.drv_cb);
      cnt++;
      if (vif.drv_cb.patt_alarm === 1'b1)
        return;
    end
    `uvm_warning(get_type_name(), $sformatf("wait_for_patt_alarm timed out after %0d cycles", max_cycles))
  endtask

  // Drive once and hold until alarm_1ms == 1
  virtual task wait_for_alarm_1ms(
    logic [2:0]  opcode,
    logic        send_pattern,
    logic        patt_recev,
    int unsigned max_cycles = 2000
  );
    int unsigned cnt = 1;
    drive_cycle(1'b1, opcode, send_pattern, patt_recev, 1'b0, 1'b0);
    if (vif.drv_cb.alarm_1ms === 1'b1) return;

    while (cnt < max_cycles) begin
      @(vif.drv_cb);
      cnt++;
      if (vif.drv_cb.alarm_1ms === 1'b1)
        return;
    end
    `uvm_warning(get_type_name(), $sformatf("wait_for_alarm_1ms timed out after %0d cycles", max_cycles))
  endtask

  // Drive once and hold until Start_1ms == 1
  virtual task wait_for_start_1ms(
    logic [2:0]  opcode       = OPCODE_SBINIT,
    logic        send_pattern = 1'b1,
    logic        patt_recev   = 1'b0,
    int unsigned max_cycles   = 100
  );
    int unsigned cnt = 1;
    drive_cycle(1'b1, opcode, send_pattern, patt_recev, 1'b0, 1'b0);
    if (vif.drv_cb.Start_1ms === 1'b1) return;

    while (cnt < max_cycles) begin
      @(vif.drv_cb);
      cnt++;
      if (vif.drv_cb.Start_1ms === 1'b1)
        return;
    end
    `uvm_warning(get_type_name(), $sformatf("wait_for_start_1ms timed out after %0d cycles", max_cycles))
  endtask

  // Drive once (clearing fifo_wr=0) and hold until FIFO is empty AND serialization finishes
  virtual task wait_for_fifo_drain(
    logic [2:0]  opcode,
    logic        send_pattern = 1'b0,
    logic        patt_recev   = 1'b0,
    int unsigned max_cycles   = 5000
  );
    int unsigned cnt       = 0;
    int unsigned quiet_cnt = 0;
    drive_cycle(1'b1, opcode, send_pattern, patt_recev, 1'b0, 1'b0);
    cnt = 1;

    while (cnt < max_cycles) begin
      if ((vif.drv_cb.Empty_Flag === 1'b1) &&
          (vif.drv_cb.Ser_En     === 1'b0) &&
          (vif.drv_cb.FIFO_RD    === 1'b0)) begin
        quiet_cnt++;
        if (quiet_cnt >= 36)
          return;
      end else begin
        quiet_cnt = 0;
      end
      @(vif.drv_cb);
      cnt++;
    end
    `uvm_warning(get_type_name(), $sformatf("wait_for_fifo_drain timed out after %0d cycles", max_cycles))
  endtask

  // Helper: execute a clean SBINIT bring-up up through Patt_Cycle_Done + optional Out_Reset_Mess loops
  virtual task run_happy_bringup(
    int unsigned detect_delay_cycles = 40,
    int unsigned out_reset_frames    = 1
  );
    drive_cycles(detect_delay_cycles, 1'b1, OPCODE_SBINIT, 1'b1, 1'b0);
    drive_cycle(1'b1, OPCODE_SBINIT, 1'b1, 1'b1);
    wait_for_patt_cycle_done(OPCODE_SBINIT, 1'b1, 1'b0, 1000);
    repeat (out_reset_frames) begin
      wait_for_alarm_32(OPCODE_SBINIT, 1'b1, 1'b0, 200);
    end
  endtask

  // Pick a random post-SBINIT 3-bit LTSM_state OPCODE (MBINIT..TRAINERROR)
  virtual function logic [2:0] pick_post_sbinit_opcode();
    logic [2:0] ops[6] = '{
      OPCODE_MBINIT, OPCODE_MBTRAIN, OPCODE_LINKINIT,
      OPCODE_ACTIVE, OPCODE_PHYRETRAIN, OPCODE_TRAINERROR
    };
    return ops[$urandom_range(0, 5)];
  endfunction

  task body();
    send_reset(4);
    drive_cycles(4, 1'b1, OPCODE_RESET, 1'b0, 1'b0);
  endtask
endclass

`endif // FSM_SBTX_BASE_SEQUENCE_SVH