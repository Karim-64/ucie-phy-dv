`ifndef VALID_CHECKER_MBRX_VC_BASE_SEQ_SVH
`define VALID_CHECKER_MBRX_VC_BASE_SEQ_SVH

class valid_checker_mbrx_VC_base_seq extends uvm_sequence#(valid_checker_mbrx_VC_sequence_item);
  `uvm_object_utils(valid_checker_mbrx_VC_base_seq)
  `uvm_declare_p_sequencer(valid_checker_mbrx_VC_sequencer)

  function new(string name = "valid_checker_mbrx_VC_base_seq");
    super.new(name);
  endfunction

  virtual task drive_vc_item(
    logic rst_n = 1'b1,
    LTSM_states ltsm_state = _RESET,
    logic sampled_bit = 1'b0,
    logic valid_en = 1'b0,
    logic width_degrade_update = 1'b0,
    logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade = 3'b011,
    logic [ERROR_THRESHOLD_LENGTH-1:0] error_threshold = '0,
    bit inject_error = 1'b0
  );
    valid_checker_mbrx_VC_sequence_item m_item;
    logic _rst_n = rst_n;
    LTSM_states _ltsm_state = ltsm_state;
    logic _sampled_bit = sampled_bit;
    logic _valid_en = valid_en;
    logic _width_degrade_update = width_degrade_update;
    logic [WIDTH_DEGRADE_LENGTH-1:0] _width_degrade = width_degrade;
    logic [ERROR_THRESHOLD_LENGTH-1:0] _error_threshold = error_threshold;
    bit _inject_error = inject_error;

    `uvm_do_with(m_item, {
      m_item.rst_n                == _rst_n;
      m_item.ltsm_state           == _ltsm_state;
      m_item.sampled_bit          == _sampled_bit;
      m_item.valid_en             == _valid_en;
      m_item.width_degrade_update == _width_degrade_update;
      m_item.width_degrade        == _width_degrade;
      m_item.error_threshold      == _error_threshold;
      m_item.inject_error         == _inject_error;
    })
    p_sequencer.seqr_aport.write(m_item);
  endtask

  virtual task drive_vc_idle(int cycles = 1);
    repeat (cycles) drive_vc_item();
  endtask

  virtual task assert_rst(int cycles = 3);
    repeat(cycles)
      drive_vc_item(.rst_n(1'b0), .ltsm_state(_RESET));
    repeat(2) drive_vc_item(.rst_n(1'b1), .ltsm_state(_SBINIT));
  endtask

  virtual task enter_ltsm_reset(int cycles = 3);
    repeat (cycles)
      drive_vc_item(.ltsm_state(_RESET), .valid_en(1'b0), .width_degrade(3'b011));
  endtask

  virtual task apply_width(
    logic [WIDTH_DEGRADE_LENGTH-1:0] wd,
    LTSM_states hold = _ACTIVE,
    logic [ERROR_THRESHOLD_LENGTH-1:0] error_threshold = '0
  );
    drive_vc_item(.ltsm_state(hold), .valid_en(1'b0),
                  .width_degrade_update(1'b1), .width_degrade(wd),
                  .error_threshold(error_threshold));
    drive_vc_item(.ltsm_state(hold), .valid_en(1'b0),
                  .width_degrade(wd), .error_threshold(error_threshold));
  endtask

  virtual task drop_en(LTSM_states st, int cycles = 2);
    repeat (cycles)
      drive_vc_item(.ltsm_state(st), .valid_en(1'b0));
  endtask

  virtual task send_ui(
    LTSM_states st,
    int unsigned ui,
    bit flip = 1'b0,
    logic valid_en = 1'b1,
    logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade = 3'b011,
    logic width_degrade_update = 1'b0,
    logic [ERROR_THRESHOLD_LENGTH-1:0] error_threshold = '0,
    logic rst_n = 1'b1
  );
    logic b;
    b = valid_checker_mbrx_VC_sequence_item::valtrain_bit(ui);
    if (flip) b = ~b;
    drive_vc_item(.rst_n(rst_n), .ltsm_state(st), .sampled_bit(b), .valid_en(valid_en),
                  .width_degrade_update(width_degrade_update), .width_degrade(width_degrade),
                  .error_threshold(error_threshold), .inject_error(flip));
  endtask

  // err_mask[i] = 1 flips UI i of the 8-UI VALTRAIN frame.
  virtual task send_frame(
    LTSM_states st,
    bit [FRAME_LENGTH-1:0] err_mask = '0,
    logic valid_en = 1'b1,
    logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade = 3'b011,
    logic width_degrade_update = 1'b0,
    logic [ERROR_THRESHOLD_LENGTH-1:0] error_threshold = '0,
    logic rst_n = 1'b1
  );
    for (int i = 0; i < FRAME_LENGTH; i++)
      send_ui(st, i, err_mask[i], valid_en, width_degrade,
              width_degrade_update, error_threshold, rst_n);
  endtask

  virtual task send_n_frames(
    LTSM_states st,
    int n,
    int error_frame = -1,
    int error_bit = -1,
    logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade = 3'b011,
    logic [ERROR_THRESHOLD_LENGTH-1:0] error_threshold = '0
  );
    bit [FRAME_LENGTH-1:0] mask;
    for (int f = 0; f < n; f++) begin
      mask = '0;
      if (f == error_frame && error_bit >= 0)
        mask[error_bit] = 1'b1;
      send_frame(st, mask, 1'b1, width_degrade, 1'b0, error_threshold);
    end
  endtask

  virtual task send_frame_with_update(
    LTSM_states st,
    logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade,
    int update_ui = -1,
    logic [WIDTH_DEGRADE_LENGTH-1:0] update_val = 3'b011
  );
    for (int i = 0; i < FRAME_LENGTH; i++) begin
      if (i == update_ui)
        send_ui(st, i, 1'b0, 1'b1, update_val, 1'b1);
      else
        send_ui(st, i, 1'b0, 1'b1, width_degrade, 1'b0);
    end
  endtask

  virtual task send_chunk(
    logic [WIDTH_DEGRADE_LENGTH-1:0] wd = 3'b011,
    int error_frame = -1,
    int error_bit = -1
  );
    send_n_frames(_ACTIVE, valid_checker_mbrx_VC_sequence_item::chunk_len_for(wd),
                  error_frame, error_bit, wd);
  endtask

  // `num_err` UIs scattered at random positions across the 128-iteration
  // test are corrupted; the rest are clean.
  virtual task send_test_with_n_ui_errors(
    LTSM_states st,
    int num_err,
    logic [ERROR_THRESHOLD_LENGTH-1:0] error_threshold,
    logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade = 3'b011
  );
    int total_ui;
    bit err_pos[];
    bit [FRAME_LENGTH-1:0] mask;
    int placed;
    int idx;

    total_ui = Total_Iterations * FRAME_LENGTH;
    err_pos  = new[total_ui];
    foreach (err_pos[i]) err_pos[i] = 1'b0;

    placed = 0;
    while (placed < num_err) begin
      idx = $urandom_range(total_ui - 1, 0);
      if (!err_pos[idx]) begin
        err_pos[idx] = 1'b1;
        placed++;
      end
    end

    for (int f = 0; f < Total_Iterations; f++) begin
      mask = '0;
      for (int i = 0; i < FRAME_LENGTH; i++)
        mask[i] = err_pos[f*FRAME_LENGTH + i];
      send_frame(st, mask, 1'b1, width_degrade, 1'b0, error_threshold);
    end
  endtask

  virtual task body();
    drive_vc_idle(1);
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VC_BASE_SEQ_SVH
