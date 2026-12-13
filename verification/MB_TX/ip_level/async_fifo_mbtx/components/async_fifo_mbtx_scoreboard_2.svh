`ifndef ASYNC_FIFO_MBTX_SCOREBOARD_SVH
`define ASYNC_FIFO_MBTX_SCOREBOARD_SVH

//=============================================================================
// async_fifo_mbtx_scoreboard
//
// Reference model:
//   * A queue of accepted write words (push on valid & irdy & wr_en & !FULL).
//   * A predicted registered read output (pop on RD_EN & !EMPTY).
//
// The DUT read data is registered (non-FWFT): the value sampled on a given
// MB_CLK edge is the word accepted on the previous MB_CLK edge. The scoreboard
// therefore compares the current output against the value predicted on the
// previous read sample, then predicts the next output.
//
// FULL/EMPTY are checked structurally by the SVA bind file; the scoreboard
// focuses on data ordering/integrity because the flag values depend on the
// two-flop CDC pointer synchronizers and are not cycle-accurate at the
// write/read boundary.
//=============================================================================
class async_fifo_mbtx_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(async_fifo_mbtx_scoreboard)

    uvm_tlm_analysis_fifo#(async_fifo_mbtx_sequence_item) sb_fifo_write;
    uvm_tlm_analysis_fifo#(async_fifo_mbtx_sequence_item) sb_fifo_read;

    integer correct_count;
    integer error_count;

    // Words accepted by the write domain, waiting to be read.
    async_fifo_mbtx_word_t ref_q[$];

    // Predicted value of lp_data_Synch on the next read-domain sample.
    async_fifo_mbtx_word_t expected_out = '0;

    // Serializes ref_q access between the two clock-domain threads.
    semaphore q_lock;

    function new(string name = "async_fifo_mbtx_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sb_fifo_write = new("sb_fifo_write", this);
        sb_fifo_read  = new("sb_fifo_read", this);
        q_lock = new(1);
        correct_count = 0;
        error_count   = 0;
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        fork
            write_domain();
            read_domain();
        join
    endtask

    //------------------------------------------------------------------
    // Write clock domain
    //------------------------------------------------------------------
    task write_domain();
        async_fifo_mbtx_sequence_item t;
        forever begin
            sb_fifo_write.get(t);

            q_lock.get();
            if (t.lclk_RST === 1'b0) begin
                // Write reset flushes the reference queue.
                ref_q.delete();
            end
            else if (t.lp_valid === 1'b1 &&
                     t.lp_irdy  === 1'b1 &&
                     t.wr_en    === 1'b1 &&
                     t.FULL     === 1'b0) begin
                ref_q.push_back(t.lp_data);
                `uvm_info("SCOREBOARD_WRITE",
                    $sformatf("Accepted write data=0x%0h queue_size=%0d",
                              t.lp_data, ref_q.size()), UVM_HIGH)
            end
            q_lock.put();
        end
    endtask

    //------------------------------------------------------------------
    // Read clock domain
    //------------------------------------------------------------------
    task read_domain();
        async_fifo_mbtx_sequence_item t;
        forever begin
            sb_fifo_read.get(t);

            q_lock.get();
            if (t.rst_n === 1'b0) begin
                // Read reset forces the registered output to zero.
                expected_out = '0;
                if (t.lp_data_Synch === '0) begin
                    correct_count++;
                end
                else begin
                    error_count++;
                    `uvm_error("ASYNC_FIFO_MBTX_SCOREBOARD",
                        $sformatf("Read output not zero during reset: got=0x%0h",
                                  t.lp_data_Synch))
                end
            end
            else begin
                // Check the output produced by the previous accepted read.
                if (t.lp_data_Synch === expected_out) begin
                    correct_count++;
                end
                else begin
                    error_count++;
                    `uvm_error("ASYNC_FIFO_MBTX_SCOREBOARD",
                        $sformatf("Read data mismatch: expected=0x%0h got=0x%0h",
                                  expected_out, t.lp_data_Synch))
                end

                // Predict the output for the next read-domain sample.
                if (t.RD_EN === 1'b1 && t.EMPTY === 1'b0) begin
                    if (ref_q.size() == 0) begin
                        error_count++;
                        `uvm_error("ASYNC_FIFO_MBTX_SCOREBOARD",
                            "Reference queue underflow on an accepted read")
                    end
                    else begin
                        expected_out = ref_q.pop_front();
                        `uvm_info("SCOREBOARD_READ",
                            $sformatf("Accepted read, next expected=0x%0h queue_size=%0d",
                                      expected_out, ref_q.size()), UVM_HIGH)
                    end
                end
            end
            q_lock.put();
        end
    endtask

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("ASYNC_FIFO_MBTX_SCOREBOARD",
            $sformatf("Total correct data checks: %0d", correct_count), UVM_LOW)
        `uvm_info("ASYNC_FIFO_MBTX_SCOREBOARD",
            $sformatf("Total error transactions: %0d", error_count), UVM_LOW)
        if (error_count != 0)
            `uvm_error("ASYNC_FIFO_MBTX_SCOREBOARD",
                $sformatf("%0d scoreboard error(s) detected", error_count))
    endfunction

endclass

`endif // ASYNC_FIFO_MBTX_SCOREBOARD_SVH
