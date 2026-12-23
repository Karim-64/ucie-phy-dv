`ifndef DEMAPPER_MBRX_SCOREBOARD_SVH
`define DEMAPPER_MBRX_SCOREBOARD_SVH

class Demapper_MBRX_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(Demapper_MBRX_scoreboard)

  localparam int DEPTH_WORDS = 16;
  localparam int CHUNK_WORDS = 4;

  typedef logic [127:0]     word_t;
  typedef logic [63:0][7:0] chunk_t;
  typedef enum {FIRST_FRAME, SECOND_FRAME} fsm_e;

  typedef struct {
    Demapper_MBRX_LCLK_sequence_item item;
    chunk_t                          exp;
    int                              rd_idx;
  } pend_t;

  uvm_analysis_export#(Demapper_MBRX_MB_sequence_item)   sb_mb_aexport;
  uvm_analysis_export#(Demapper_MBRX_LCLK_sequence_item) sb_lclk_aexport;
  uvm_tlm_analysis_fifo#(Demapper_MBRX_MB_sequence_item)   sb_fifo_write;
  uvm_tlm_analysis_fifo#(Demapper_MBRX_LCLK_sequence_item) sb_fifo_read;

  int pass_count  = 0;
  int error_count = 0;

  semaphore q_lock;

  // ---------------- FIFO model ----------------
  word_t mem [0:DEPTH_WORDS-1];
  int wr_cnt = 0, rd_cnt = 0;

  bit r_rst_active = 0;

  pend_t pend_q[$];

  // ---------------- WR_Control + Timer model (CLK domain) ----------------
  bit [WIDTH_DEGRADE_LENGTH-1:0] wd_reg = 3'b011;
  fsm_e      current_state   = FIRST_FRAME;
  bit [1:0]  frame_count     = 0;
  bit        processing_test = 0;
  bit [63:0] back_reg        = 0;
  bit                WR_EN   = 0;
  bit [W_D_SIZE-1:0] WR_DATA = 0;
  bit [1:0]  timer_count = 0;
  bit        timer_busy  = 0;
  bit        event_in    = 0;

  function new(string name = "Demapper_MBRX_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_mb_aexport   = new("sb_mb_aexport", this);
    sb_lclk_aexport = new("sb_lclk_aexport", this);
    sb_fifo_write   = new("sb_fifo_write", this);
    sb_fifo_read    = new("sb_fifo_read",  this);
    q_lock = new(1);
    foreach (mem[i]) mem[i] = '0;
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sb_mb_aexport.connect(sb_fifo_write.analysis_export);
    sb_lclk_aexport.connect(sb_fifo_read.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    fork
      // ---------------- write domain ----------------
      begin
        Demapper_MBRX_MB_sequence_item w;
        forever begin
          sb_fifo_write.get(w);

          resolve_pending(w.r_rst_n === 1'b0);

          r_rst_active = (w.r_rst_n === 1'b0);

          if (r_rst_active) reset_write(w);
          else              evaluate_write(w);
        end
      end
      // ---------------- read domain -----------------
      begin
        Demapper_MBRX_LCLK_sequence_item r;
        forever begin
          sb_fifo_read.get(r);

          #0;
          while (sb_fifo_write.used() != 0) #0;

          evaluate_read(r);
        end
      end
    join
  endtask

  //===================================================================
  // helpers
  //===================================================================
  function chunk_t read_chunk(int base);
    chunk_t c;
    for (int i = 0; i < CHUNK_WORDS; i++)
      for (int j = 0; j < 16; j++)
        c[i*16 + j] = mem[(base + i) % DEPTH_WORDS][8*j +: 8];
    return c;
  endfunction

  function chunk_t expected_chunk(int base);
    if (r_rst_active) return '0;
    return read_chunk(base);
  endfunction

  function void resolve_pending(bit reset_seen);
    while (pend_q.size() > 0) begin
      pend_t p = pend_q.pop_front();
      bit ok = (p.item.pl_data === p.exp) || (reset_seen && p.item.pl_data === '0);

      if (ok) begin
        `uvm_info("SB_POP", $sformatf("chunk@%0d OK", p.rd_idx % DEPTH_WORDS), UVM_HIGH)
        pass_count++;
      end else begin
        `uvm_error("DEMAPPER_MBRX_SB",
          $sformatf("Chunk mismatch at word %0d (slot %0d):\n  expected=%h\n  got     =%h",
                    p.rd_idx, p.rd_idx % DEPTH_WORDS, p.exp, p.item.pl_data))
        error_count++;
      end
    end
  endfunction

  //===================================================================
  // Write domain
  //===================================================================
  task reset_write(Demapper_MBRX_MB_sequence_item w);
    q_lock.get();

    wd_reg = 3'b011; current_state = FIRST_FRAME; frame_count = 0;
    processing_test = 0; back_reg = 0; WR_EN = 0; WR_DATA = 0;
    timer_count = 0; timer_busy = 0; event_in = 0;
    wr_cnt = 0;
    foreach (mem[i]) mem[i] = '0;          // write reset clears the memory

    if (w.o_full !== 1'b0) begin
      `uvm_error("DEMAPPER_MBRX_SB",
        $sformatf("o_full Mismatch in reset! Exp: 0, Act: %0b", w.o_full))
      error_count++;
    end else pass_count++;

    q_lock.put();
  endtask

  task evaluate_write(Demapper_MBRX_MB_sequence_item mb);
    bit [WIDTH_DEGRADE_LENGTH-1:0] c_wd_reg          = wd_reg;
    fsm_e                          c_current_state   = current_state;
    bit [1:0]                      c_frame_count     = frame_count;
    bit                            c_processing_test = processing_test;
    bit [63:0]                     c_back_reg        = back_reg;
    bit                            c_WR_EN           = WR_EN;
    bit [W_D_SIZE-1:0]             c_WR_DATA         = WR_DATA;
    bit [1:0]                      c_count           = timer_count;
    bit                            c_busy            = timer_busy;

    bit en = (mb.ltsm_state == _ACTIVE);
    bit dd = mb.deser_done;

    q_lock.get();

    if ((wr_cnt - rd_cnt) >= DEPTH_WORDS && mb.o_full !== 1'b1) begin
      `uvm_error("DEMAPPER_MBRX_SB",
        $sformatf("o_full should be 1: wr_cnt=%0d rd_cnt=%0d", wr_cnt, rd_cnt))
      error_count++;
    end else pass_count++;

    if (c_WR_EN && mb.o_full === 1'b0) begin
      mem[wr_cnt % DEPTH_WORDS] = c_WR_DATA;
      `uvm_info("SB_WRITE", $sformatf("slot=%0d data=%h", wr_cnt % DEPTH_WORDS, c_WR_DATA), UVM_HIGH)
      wr_cnt++;
    end

    // WR_Control: frame_count / processing_test
    if (en && dd && (c_wd_reg == 3'b011 || c_current_state == SECOND_FRAME)) begin
      if (c_frame_count == 2'd3) begin frame_count = 0; processing_test = 0; end
      else begin frame_count = c_frame_count + 2'd1; processing_test = 1; end
    end

    // wd_reg
    if (mb.width_degrade_update && !c_processing_test)
      wd_reg = mb.width_degrade;

    // FSM
    if (c_current_state == FIRST_FRAME) begin
      if (en && dd && (c_wd_reg == 3'b001 || c_wd_reg == 3'b010))
        current_state = SECOND_FRAME;
    end else begin
      if (en && dd) current_state = FIRST_FRAME;
    end

    // WR_EN / WR_DATA / back_reg
    if (c_current_state == FIRST_FRAME) begin
      WR_EN = 0; back_reg = 0;
      if (en && dd) begin
        case (c_wd_reg)
          3'b001:  back_reg = mb.ip_bytes[63:0];
          3'b010:  back_reg = mb.ip_bytes[127:64];
          3'b011:  begin WR_EN = 1; WR_DATA = mb.ip_bytes; end
          default: WR_EN = 0;
        endcase
      end
    end else begin
      if (en && dd) begin
        WR_EN   = 1;
        WR_DATA = (c_wd_reg == 3'b001) ? {mb.ip_bytes[63:0],  c_back_reg}
                                       : {mb.ip_bytes[127:64], c_back_reg};
      end
    end

    // Timer (NO_OF_CYCLES = 3) + event_in
    if ((mb.dete_succ || mb.valid_frame_err) || c_busy) begin
      timer_busy = 1;
      if (c_count == 2'd2) begin timer_busy = 0; timer_count = 0; end
      else                 timer_count = c_count + 2'd1;
    end
    event_in = (c_count == 2'd2) ? !mb.valid_detected : 1'b0;

    q_lock.put();
  endtask


  function void check_in_reset(Demapper_MBRX_LCLK_sequence_item r);
    bit     l_rst     = (r.l_rst_n === 1'b0);
    bit     has_error = 0;
    chunk_t exp;

    if (l_rst) rd_cnt = 0;                 

    exp = expected_chunk(rd_cnt);     
    if (r.pl_data !== 0) begin
      `uvm_error("DEMAPPER_MBRX_SB",
        $sformatf("pl_data Mismatch in reset! Exp: 0x%0h, Act: 0x%0h", exp, r.pl_data))
      has_error = 1;
    end

    if (l_rst) begin
      if (r.pl_valid !== 1'b0) begin
        `uvm_error("DEMAPPER_MBRX_SB", $sformatf("pl_valid Mismatch in reset! Exp: 0, Act: %0b", r.pl_valid))
        has_error = 1;
      end
      if (r.pl_error !== 1'b0) begin
        `uvm_error("DEMAPPER_MBRX_SB", $sformatf("pl_error Mismatch in reset! Exp: 0, Act: %0b", r.pl_error))
        has_error = 1;
      end
      if (r.mb_rx_done !== 1'b0) begin
        `uvm_error("DEMAPPER_MBRX_SB", $sformatf("mb_rx_done Mismatch in reset! Exp: 0, Act: %0b", r.mb_rx_done))
        has_error = 1;
      end
      if (r.o_empty !== 1'b1) begin
        `uvm_error("DEMAPPER_MBRX_SB", $sformatf("o_empty Mismatch in reset! Exp: 1, Act: %0b", r.o_empty))
        has_error = 1;
      end
    end
    else begin
      if (r.pl_valid === 1'b1 && r.o_empty === 1'b0)
        rd_cnt += CHUNK_WORDS;
    end

    if (has_error) error_count++; else pass_count++;
  endfunction

  task evaluate_read(Demapper_MBRX_LCLK_sequence_item r);
    bit has_error = 0;
    pend_t p;

    q_lock.get();

    if (r_rst_active || r.l_rst_n === 1'b0) begin
      check_in_reset(r);
      q_lock.put();
      return;
    end

    if (r.pl_error === 1'b1 && r.pl_valid !== 1'b1) begin
      `uvm_error("DEMAPPER_MBRX_SB", "pl_error=1 but pl_valid=0")
      has_error = 1;
    end

    if (r.pl_valid === 1'b1 && r.o_empty === 1'b0) begin
      p.item   = r;
      p.exp    = read_chunk(rd_cnt);
      p.rd_idx = rd_cnt;
      pend_q.push_back(p);
      rd_cnt += CHUNK_WORDS;
    end

    if (has_error) error_count++; else pass_count++;

    q_lock.put();
  endtask

  //===================================================================
  function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    resolve_pending(1'b0);
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("DEMAPPER_MBRX_SB", "==================================================", UVM_NONE)
    `uvm_info("DEMAPPER_MBRX_SB", "          SCOREBOARD SUMMARY REPORT", UVM_NONE)
    `uvm_info("DEMAPPER_MBRX_SB", $sformatf("Pass Count  : %0d", pass_count), UVM_NONE)
    `uvm_info("DEMAPPER_MBRX_SB", $sformatf("Error Count : %0d", error_count), UVM_NONE)
    `uvm_info("DEMAPPER_MBRX_SB", "==================================================", UVM_NONE)
  endfunction

endclass

`endif // DEMAPPER_MBRX_SCOREBOARD_SVH