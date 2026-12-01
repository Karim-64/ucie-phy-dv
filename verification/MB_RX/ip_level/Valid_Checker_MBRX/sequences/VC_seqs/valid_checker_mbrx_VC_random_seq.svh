`ifndef VALID_CHECKER_MBRX_VC_RANDOM_SEQ_SVH
`define VALID_CHECKER_MBRX_VC_RANDOM_SEQ_SVH

class valid_checker_mbrx_VC_random_seq extends valid_checker_mbrx_VC_base_seq;
  `uvm_object_utils(valid_checker_mbrx_VC_random_seq)
  `uvm_declare_p_sequencer(valid_checker_mbrx_VC_sequencer)

  rand int no_cycles;
  rand bit align_pattern;

  LTSM_states current_state;

  // Mirrors the DUT's internal `Count` register (Count Transitions
  // always_ff), NOT a free-running counter. `Count` only advances when
  // the LTSM was in a checker state with Valid_EN high on the PREVIOUS
  // cycle; otherwise it holds at 0. A naive "ui++ every cycle" drifts
  // out of sync with the real Count the first time change_state/
  // valid_en/rst_n disrupts the run (~10% chance per cycle here), and
  // never resyncs - after that, "aligned" stimulus is really just
  // noise. ui_shadow is updated AFTER each item using that item's own
  // (just-chosen) fields, exactly like the RTL's NBA would.
  int unsigned ui_shadow;

  constraint c_align_pattern {
    align_pattern dist {1'b1 := 70, 1'b0 := 30};
  }

  constraint c_no_cycles {
    no_cycles dist {
      [64:256]    := 30,
      [257:1024]  := 50,
      [1025:2048] := 20
    };
  }

  function new(string name = "valid_checker_mbrx_VC_random_seq");
    super.new(name);
    current_state = _RESET;
    ui_shadow     = 0;
  endfunction

  // Same update rule as the DUT's "Count Transitions" always_ff,
  // driven by the item that was JUST sent (its rst_n/ltsm_state/
  // valid_en decide what Count becomes for the NEXT cycle).
  virtual function void advance_ui_shadow(valid_checker_mbrx_VC_sequence_item it);
    if (!it.rst_n)
      ui_shadow = 0;
    else if (valid_checker_mbrx_VC_sequence_item::is_checker_state(it.ltsm_state) && it.valid_en)
      ui_shadow = (ui_shadow == FRAME_LENGTH - 1) ? 0 : ui_shadow + 1;
    else
      ui_shadow = 0;
  endfunction

  virtual task body();
    valid_checker_mbrx_VC_sequence_item m_item;

    enter_ltsm_reset();
    apply_width(3'b011, _RESET);
    // enter_ltsm_reset()/apply_width() both hold Valid_EN low, so the
    // DUT's Count stays at 0 - matches ui_shadow's initial value.

    repeat (10) begin
      assert (this.randomize())
      else
        `uvm_fatal(get_type_name(), "Failed to randomize CAT-07 knobs")

      repeat (no_cycles) begin
        m_item = valid_checker_mbrx_VC_sequence_item::type_id::create("m_item");
        if (align_pattern) begin
          assert( m_item.randomize() with {
            last_state == current_state;
            sampled_bit == (valid_checker_mbrx_VC_sequence_item::valtrain_bit(ui_shadow) ^ inject_error);
          })
          else
            `uvm_fatal(get_type_name(), "item randomize failed")
        end else begin
          assert( m_item.randomize() with {
            last_state == current_state;
          })
          else
            `uvm_fatal(get_type_name(), "item randomize failed")
        end
        current_state = m_item.ltsm_state;
        `uvm_send(m_item)
        p_sequencer.seqr_aport.write(m_item);
        advance_ui_shadow(m_item);
      end
    end

    drive_vc_idle(2);
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VC_RANDOM_SEQ_SVH
