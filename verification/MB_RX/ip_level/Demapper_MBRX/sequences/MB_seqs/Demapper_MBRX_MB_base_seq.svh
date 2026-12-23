`ifndef DEMAPPER_MBRX_MB_BASE_SEQ_SVH
`define DEMAPPER_MBRX_MB_BASE_SEQ_SVH

class Demapper_MBRX_MB_base_seq extends uvm_sequence#(Demapper_MBRX_MB_sequence_item);
  `uvm_object_utils(Demapper_MBRX_MB_base_seq)
  `uvm_declare_p_sequencer(Demapper_MBRX_MB_sequencer)

  int unsigned n_chunks = 3;

  function new(string name = "Demapper_MBRX_MB_base_seq");
    super.new(name);
  endfunction

  // Drive a single MB cycle and notify the MB monitor/scoreboard aport.
  // ip_bytes is ALWAYS randomized by the seq_item (nothing else is random).
  virtual task drive_mb_item(
    logic r_rst_n                                  = 1'b1,
    logic valid_detected                           = 1'b0,
    logic width_degrade_update                     = 1'b0,
    logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade = 3'b011,
    logic valid_frame_err                          = 1'b0,
    logic dete_succ                                = 1'b0,
    logic deser_done                               = 1'b0,
    LTSM_states ltsm_state                         = _RESET
  );
    Demapper_MBRX_MB_sequence_item m_item;
    m_item = Demapper_MBRX_MB_sequence_item::type_id::create("m_item");

    start_item(m_item);
    if (!m_item.randomize(ip_bytes))
      `uvm_fatal(get_type_name(), "randomize(ip_bytes) failed")
    m_item.r_rst_n              = r_rst_n;
    m_item.valid_detected       = valid_detected;
    m_item.width_degrade_update = width_degrade_update;
    m_item.width_degrade        = width_degrade;
    m_item.valid_frame_err      = valid_frame_err;
    m_item.dete_succ            = dete_succ;
    m_item.deser_done           = deser_done;
    m_item.ltsm_state           = ltsm_state;
    finish_item(m_item);

    p_sequencer.seqr_aport.write(m_item);
  endtask

  virtual task apply_reset(int cycles = 2);
    repeat (cycles)
        drive_mb_item(
            .r_rst_n(1'b0),
            .ltsm_state(_RESET)
        );

    drive_mb_item(
      .r_rst_n(1'b1),
      .ltsm_state(_RESET)
    );
  endtask

   // N idle cycles (default state)
  virtual task drive_mb_idle(int cycles = 1);
    repeat (cycles) drive_mb_item();
  endtask

  // N idle cycles with a given LTSM state / width
  virtual task idle(int n, LTSM_states st = _ACTIVE,
                    logic [WIDTH_DEGRADE_LENGTH-1:0] w = 3'b011);
    repeat (n) drive_mb_item(.ltsm_state(st), .width_degrade(w));
  endtask

  // same as Chunk_Length in Valid_Checker: x16 -> 4 frames, x8 -> 8 frames
  function int unsigned frames_per_chunk(logic [WIDTH_DEGRADE_LENGTH-1:0] w);
    return (w == 3'b011) ? 4 : 8;
  endfunction

  // Apply a width update
  virtual task apply_width_update(
      logic [WIDTH_DEGRADE_LENGTH-1:0] width,
      LTSM_states st
  );
      drive_mb_item(
          .width_degrade_update(1'b1),
          .width_degrade(width),
          .ltsm_state(st)
      );
  endtask

  virtual task send_width_update(
      logic [WIDTH_DEGRADE_LENGTH-1:0] width = 3'b011,
      LTSM_states st = _MBTRAIN_REPAIR
  );
      apply_width_update(width, st);
  endtask

  // One-cycle result pulse (Dete_Succ or Valid_Frame_Error)
  virtual task send_result(bit err, LTSM_states st = _ACTIVE,
                           logic [WIDTH_DEGRADE_LENGTH-1:0] w = 3'b011);
    drive_mb_item(.dete_succ(!err), .valid_frame_err(err),
                  .ltsm_state(st), .width_degrade(w));
  endtask

  // One chunk: Valid_Detected pulse -> nframes x (Deser_Done + random data)
  //            -> result -> chunk_gap idles
  //   result_delay : 0 = result in the SAME cycle as the last Deser_Done
  //                  d>0 = result d cycles after the last Deser_Done
  //   nframes      : 0 = full chunk (4 or 8 by width); >0 = partial chunk
  virtual task send_chunk(
      logic [WIDTH_DEGRADE_LENGTH-1:0] w = 3'b011,
      bit          is_err       = 0,
      int unsigned chunk_gap    = 1,
      bit          with_vd      = 1,
      LTSM_states  st           = _ACTIVE);
    int unsigned nf = frames_per_chunk(w);
    bit last;

    if (with_vd)
      drive_mb_item(.valid_detected(1'b1), .ltsm_state(st), .width_degrade(w));

    for (int f = 0; f < nf; f++) begin
      last = (f == nf-1);

      repeat (6)
            drive_mb_item( .ltsm_state(st), .width_degrade(w));

      drive_mb_item(.deser_done(1'b1),
                    .dete_succ      (last && !is_err),
                    .valid_frame_err(last && is_err),
                    .ltsm_state(st), .width_degrade(w));
    end

    idle(chunk_gap, st, w);
  endtask

  virtual task body();
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_BASE_SEQ_SVH