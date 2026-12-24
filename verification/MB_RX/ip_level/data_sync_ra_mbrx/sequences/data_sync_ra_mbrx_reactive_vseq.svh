
`ifndef DATA_SYNC_RA_MBRX_REACTIVE_VSEQ_SEQUENCE_SVH
`define DATA_SYNC_RA_MBRX_REACTIVE_VSEQ_SEQUENCE_SVH

class data_sync_reactive_vseq extends uvm_sequence #(uvm_sequence_item);
  `uvm_object_param_utils(data_sync_reactive_vseq)
  `uvm_declare_p_sequencer(data_sync_ra_mbrx_parent_sequencer)

  int num_transactions = 50;

  function new(string name = "data_sync_reactive_vseq");
    super.new(name);
  endfunction


  // Apply overlapping fast and slow resets.
  virtual task apply_coherent_reset(
    int fast_cycles = 6,
    int slow_cycles = 4
  );
    fast_reset_seq f_rst;
    slow_reset_seq s_rst;

    f_rst = fast_reset_seq::type_id::create("f_rst");
    s_rst = slow_reset_seq::type_id::create("s_rst");

    p_sequencer.slow_sqr.seqr_fifo.flush();

    fork
      begin
        assert(f_rst.randomize() with {
          hold_cycles == local::fast_cycles;
        });
        f_rst.start(p_sequencer.fast_sqr);
      end

      begin
        assert(s_rst.randomize() with {
          hold_cycles == local::slow_cycles;
        });
        s_rst.start(p_sequencer.slow_sqr);
      end
    join
  endtask


  // Wait until Req_Syn is observed high.
  virtual task wait_for_req_syn_assert();
    data_sync_ra_mbrx_sequence_item slow_rsp;

    forever begin
      p_sequencer.slow_sqr.seqr_fifo.get(slow_rsp);

      if (slow_rsp.slow_reset === 1'b1 &&
          slow_rsp.Req_Syn    === 1'b1)
        break;
    end
  endtask


  // Wait until Req_Syn is observed high and subsequently low.
  virtual task wait_for_req_syn_pulse();
    data_sync_ra_mbrx_sequence_item slow_rsp;

    // Wait for assertion.
    forever begin
      p_sequencer.slow_sqr.seqr_fifo.get(slow_rsp);

      if (slow_rsp.slow_reset === 1'b1 &&
          slow_rsp.Req_Syn    === 1'b1)
        break;
    end

    // Wait for deassertion.
    forever begin
      p_sequencer.slow_sqr.seqr_fifo.get(slow_rsp);

      if (slow_rsp.slow_reset === 1'b1 &&
          slow_rsp.Req_Syn    === 1'b0)
        break;
    end
  endtask


  // Wait four fast-clock edges after Req_Syn deasserts.
  virtual task wait_for_source_idle();
    fast_idle_wait_seq wait_seq;

    wait_seq = fast_idle_wait_seq::type_id::create("wait_seq");

    assert(wait_seq.randomize() with {
      wait_cycles == 4;
    });

    wait_seq.start(p_sequencer.fast_sqr);
  endtask


  // Send one normal request and wait for its complete handshake.
  virtual task send_normal_transaction(
    logic [15:0] data,
    bit mutate = 1'b0
  );
    fast_req_pulse_seq req_seq;

    req_seq = fast_req_pulse_seq::type_id::create("req_seq");

    assert(req_seq.randomize() with {
      data_val          == local::data;
      mutate_next_cycle == local::mutate;
    });

    req_seq.start(p_sequencer.fast_sqr);

    wait_for_req_syn_pulse();
    wait_for_source_idle();
  endtask


  // Send a second request while the first request is outstanding.
  // The top-level clock configuration must ensure the second pulse
  // reaches the DUT before the first handshake completes.
  virtual task send_busy_request(
    logic [15:0] original_data
  );
    fast_req_pulse_seq busy_seq;

    busy_seq = fast_req_pulse_seq::type_id::create("busy_seq");

    assert(busy_seq.randomize() with {
      data_val          == ~local::original_data;
      mutate_next_cycle == 1'b0;
    });

    busy_seq.start(p_sequencer.fast_sqr);
  endtask


  // Normal transfers with different data patterns.
  virtual task run_normal_traffic();
    logic [15:0] patterns[$];

    patterns.push_back(16'h0000);
    patterns.push_back(16'hFFFF);
    patterns.push_back(16'hAAAA);
    patterns.push_back(16'h5555);
    patterns.push_back(16'h00FF);
    patterns.push_back(16'hFF00);
    patterns.push_back(16'h0F0F);
    patterns.push_back(16'hF0F0);

    foreach (patterns[i]) begin
      send_normal_transaction(patterns[i], 1'b1);
    end
  endtask


  // Random traffic with periodic busy requests.
  virtual task run_random_traffic();
    fast_req_pulse_seq req_seq;
    fast_req_pulse_seq busy_seq;

    for (int i = 0; i < num_transactions; i++) begin

      req_seq = fast_req_pulse_seq::type_id::create("req_seq");

      assert(req_seq.randomize());

      req_seq.start(p_sequencer.fast_sqr);

      // Every tenth transaction, inject a busy request.
      if (i % 10 == 5) begin
        busy_seq = fast_req_pulse_seq::type_id::create("busy_seq");

        assert(busy_seq.randomize() with {
          data_val          == ~req_seq.data_val;
          mutate_next_cycle == 1'b0;
        });

        busy_seq.start(p_sequencer.fast_sqr);
      end

      wait_for_req_syn_pulse();
      wait_for_source_idle();
    end
  endtask


  // Test Req_Src held high across multiple fast-clock cycles.
  // For a second transfer to occur, the hold interval must extend
  // beyond completion of the first handshake.
  virtual task run_held_high_request_test();
    fast_req_hold_seq hold_seq;

    hold_seq = fast_req_hold_seq::type_id::create("hold_seq");

    assert(hold_seq.randomize() with {
      data_val    == 16'hA5A5;
      hold_cycles == 12;
    });

    hold_seq.start(p_sequencer.fast_sqr);

    // Drain the observed request pulses.
    // This test expects at least two transfers under a clock
    // configuration that keeps Req_Src high through the first completion.
    wait_for_req_syn_pulse();
    wait_for_source_idle();

    wait_for_req_syn_pulse();
    wait_for_source_idle();
  endtask


  // Reset the fast domain while a request is outstanding.
  virtual task run_fast_reset_during_transfer();
    fast_req_pulse_seq req_seq;
    fast_reset_seq f_rst;

    req_seq = fast_req_pulse_seq::type_id::create("req_seq");

    assert(req_seq.randomize());
    req_seq.start(p_sequencer.fast_sqr);

    wait_for_req_syn_assert();

    f_rst = fast_reset_seq::type_id::create("f_rst");

    assert(f_rst.randomize() with {
      hold_cycles == 6;
    });

    f_rst.start(p_sequencer.fast_sqr);

    // Restore a known state before subsequent traffic.
    apply_coherent_reset();
  endtask


  // Reset the slow domain while a request is outstanding.
  virtual task run_slow_reset_during_transfer();
    fast_req_pulse_seq req_seq;
    slow_reset_seq s_rst;

    req_seq = fast_req_pulse_seq::type_id::create("req_seq");

    assert(req_seq.randomize());
    req_seq.start(p_sequencer.fast_sqr);

    wait_for_req_syn_assert();

    s_rst = slow_reset_seq::type_id::create("s_rst");

    assert(s_rst.randomize() with {
      hold_cycles == 4;
    });

    s_rst.start(p_sequencer.slow_sqr);

    // Restore a known state before subsequent traffic.
    apply_coherent_reset();
  endtask


  // Assert reset shortly after a source request.
  // Whether this happens before Req_Syn depends on the clock
  // relationship selected by the top-level test.
  virtual task run_reset_soon_after_request();
    fast_req_pulse_seq req_seq;
    slow_reset_seq s_rst;

    req_seq = fast_req_pulse_seq::type_id::create("req_seq");

    assert(req_seq.randomize());
    req_seq.start(p_sequencer.fast_sqr);

    s_rst = slow_reset_seq::type_id::create("s_rst");

    assert(s_rst.randomize() with {
      hold_cycles == 4;
    });

    s_rst.start(p_sequencer.slow_sqr);

    apply_coherent_reset();
  endtask


  // Long idle interval followed by a normal request.
  virtual task run_long_idle_test();
    fast_idle_wait_seq wait_seq;

    wait_seq = fast_idle_wait_seq::type_id::create("wait_seq");

    assert(wait_seq.randomize() with {
      wait_cycles == 20;
    });

    wait_seq.start(p_sequencer.fast_sqr);

    send_normal_transaction(16'hC33C, 1'b0);
  endtask


  virtual task body();

    // 1. Startup reset.
    apply_coherent_reset(6, 4);

    // 2. Normal directed traffic.
    run_normal_traffic();

    // 3. Random traffic and busy-request injection.
    run_random_traffic();

    // 4. Req_Src held high.
    run_held_high_request_test();

    // 5. Long idle followed by a request.
    run_long_idle_test();

    // 6. Reset the fast domain during a transfer.
    run_fast_reset_during_transfer();

    // 7. Reset the slow domain during a transfer.
    run_slow_reset_during_transfer();

    // 8. Reset shortly after a request.
    run_reset_soon_after_request();

    // 9. Verify recovery after all reset scenarios.
    run_normal_traffic();

  endtask

endclass

`endif // DATA_SYNC_RA_MBRX_REACTIVE_VSEQ_SEQUENCE_SVH
