`ifndef VALID_CHECKER_MBRX_VC_SEQUENCE_ITEM_SVH
`define VALID_CHECKER_MBRX_VC_SEQUENCE_ITEM_SVH

class valid_checker_mbrx_VC_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(valid_checker_mbrx_VC_sequence_item)

  // Stimulus fields (driven to the VC interface)
  rand logic                                   rst_n;
  rand LTSM_states                             ltsm_state;
  rand logic                                   sampled_bit;
  rand logic                                   valid_en;
  rand logic                                   width_degrade_update;
  rand logic [WIDTH_DEGRADE_LENGTH-1:0]        width_degrade;
  rand logic [ERROR_THRESHOLD_LENGTH-1:0]      error_threshold;

  // Error injection: 1 = this UI is inverted vs VALTRAIN (1111_0000)
  rand bit inject_error;

  // Response fields (sampled from the VC interface)
  logic seq_done;
  logic detec_succ;
  logic valid_frame_error;
  logic chunk_error_free;
  logic chunk_errored;

  rand bit change_state;
  rand LTSM_states last_state;

  // --------------------------------------------------------------------------
  // Constraints — cover every legal DUT input combination
  // Directed sequences override with `uvm_do_with`; CAT-07 randomizes freely.
  // --------------------------------------------------------------------------
  constraint c_rst_n {
    rst_n dist {1'b1 := 999, 1'b0 := 1};
  }

  constraint c_valid_en {
    valid_en dist {1'b1 := 99, 1'b0 := 1};
  }

  constraint c_change_state {
    change_state dist {1'b0 := 999, 1'b1 := 1};
  }

  constraint c_ltsm_state {
    if (change_state) {
      ltsm_state dist {
        _ACTIVE                   := 35,
        _MBINIT_REPAIRVAL         := 35,
        _MBTRAIN_VALVREF          := 15,
        _MBTRAIN_VALTRAINCENTER   := 15,
        _MBTRAIN_VALTRAINVREF     := 15,
        _RESET                    := 3,
        _SBINIT                   := 1,
        _MBINIT_PARAM             := 1,
        _MBINIT_CAL               := 1,
        _MBINIT_REPAIRCLK         := 1,
        _MBINIT_REVERSALMB        := 1,
        _MBINIT_REPAIRMB          := 1,
        _MBTRAIN_DATAVREF         := 1,
        _MBTRAIN_SPEEDIDLE        := 1,
        _MBTRAIN_TXSELFCAL        := 1,
        _MBTRAIN_RXCLKCAL         := 1,
        _MBTRAIN_DATATRAINCENTER1 := 1,
        _MBTRAIN_DATATRAINVREF    := 1,
        _MBTRAIN_RXDESKEW         := 1,
        _MBTRAIN_DATATRAINCENTER2 := 1,
        _MBTRAIN_LINKSPEED        := 1,
        _MBTRAIN_REPAIR           := 1,
        _LINKINIT                 := 1,
        _PHYRETRAIN               := 1,
        _TRAINERROR               := 1
      };
    }
    else {
      ltsm_state == last_state;
    }
  }

  constraint c_width_degrade_update {
    width_degrade_update dist {1'b0 := 99, 1'b1 := 1};
  }

  constraint c_width_degrade {
    width_degrade dist {
      3'b011 := 50,                 // normal width, Chunk_Length = 4
      3'b001 := 20,  3'b010 := 20,   // degraded
      3'b000 := 2,  3'b100 := 2,  3'b101 := 2,  3'b110 := 2,  3'b111 := 2
    };
  }

  constraint c_error_threshold {
    error_threshold dist {
      16'h0000            := 20,    // any UI error fails MBTRAIN
      [16'h0001:16'h0010] := 25,
      [16'h0011:16'h0080] := 25,    // around Total_Iterations
      [16'h0081:16'h0400] := 20,    // around 128*8 UI
      [16'h0401:16'hFFFF] := 10
    };
  }

  constraint c_sampled_bit {
    sampled_bit dist {1'b1 := 50, 1'b0 := 50};
  }

  constraint c_inject_error {
    inject_error dist {1'b0 := 85, 1'b1 := 15};
  }

  function new(string name = "valid_checker_mbrx_VC_sequence_item");
    super.new(name);
    last_state = _RESET;
  endfunction

  // VALTRAIN pattern 1111_0000: Valid_Frame[0] is the first UI.
  static function bit valtrain_bit(int unsigned ui);
    return Valid_Frame[ui % FRAME_LENGTH];
  endfunction

  static function bit is_checker_state(LTSM_states st);
    return (st == _ACTIVE ||
            st == _MBINIT_REPAIRVAL ||
            st == _MBTRAIN_VALVREF ||
            st == _MBTRAIN_VALTRAINCENTER ||
            st == _MBTRAIN_VALTRAINVREF);
  endfunction

  static function bit is_mbtrain_valid_state(LTSM_states st);
    return (st == _MBTRAIN_VALVREF ||
            st == _MBTRAIN_VALTRAINCENTER ||
            st == _MBTRAIN_VALTRAINVREF);
  endfunction

  static function int unsigned chunk_len_for(logic [WIDTH_DEGRADE_LENGTH-1:0] wd);
    return (wd == 3'b011) ? 4 : 8;
  endfunction

  virtual function void do_copy(uvm_object rhs);
    valid_checker_mbrx_VC_sequence_item rhs_;
    super.do_copy(rhs);
    if (!$cast(rhs_, rhs)) return;
    rst_n                = rhs_.rst_n;
    ltsm_state           = rhs_.ltsm_state;
    sampled_bit          = rhs_.sampled_bit;
    valid_en             = rhs_.valid_en;
    width_degrade_update = rhs_.width_degrade_update;
    width_degrade        = rhs_.width_degrade;
    error_threshold      = rhs_.error_threshold;
    inject_error         = rhs_.inject_error;
    seq_done             = rhs_.seq_done;
    detec_succ           = rhs_.detec_succ;
    valid_frame_error    = rhs_.valid_frame_error;
    chunk_error_free     = rhs_.chunk_error_free;
    chunk_errored        = rhs_.chunk_errored;
  endfunction

  virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
    valid_checker_mbrx_VC_sequence_item rhs_;
    bit eq;
    eq = super.do_compare(rhs, comparer);
    if (!$cast(rhs_, rhs)) return 0;
    eq &= (rst_n                === rhs_.rst_n);
    eq &= (ltsm_state           === rhs_.ltsm_state);
    eq &= (sampled_bit          === rhs_.sampled_bit);
    eq &= (valid_en             === rhs_.valid_en);
    eq &= (width_degrade_update === rhs_.width_degrade_update);
    eq &= (width_degrade        === rhs_.width_degrade);
    eq &= (error_threshold      === rhs_.error_threshold);
    eq &= (seq_done             === rhs_.seq_done);
    eq &= (detec_succ           === rhs_.detec_succ);
    eq &= (valid_frame_error    === rhs_.valid_frame_error);
    eq &= (chunk_error_free     === rhs_.chunk_error_free);
    eq &= (chunk_errored        === rhs_.chunk_errored);
    return eq;
  endfunction

  function void post_randomize();
    last_state = ltsm_state;
  endfunction

  virtual function string convert2string();
    return $sformatf("valid_checker_mbrx_VC_seq_item: rst_n=%0b ltsm_state=%s sampled_bit=%0b inject_error=%0b valid_en=%0b width_degrade_update=%0b width_degrade=0x%0h error_threshold=0x%0h seq_done=%0b detec_succ=%0b valid_frame_error=%0b chunk_error_free=%0b chunk_errored=%0b",
      rst_n, ltsm_state.name(), sampled_bit, inject_error, valid_en, width_degrade_update, width_degrade, error_threshold, seq_done, detec_succ, valid_frame_error, chunk_error_free, chunk_errored);
  endfunction
endclass

`endif // VALID_CHECKER_MBRX_VC_SEQUENCE_ITEM_SVH
