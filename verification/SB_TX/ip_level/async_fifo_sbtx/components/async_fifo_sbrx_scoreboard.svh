`ifndef ASYNC_FIFO_SBRX_SCOREBOARD_SVH
`define ASYNC_FIFO_SBRX_SCOREBOARD_SVH

// Pure black-box behavioral scoreboard for Async_fifo_SBTX
// - Parameterized depth F_DEPTH (64)
// - 64-bit data + 3 sideband markers (Data_Marker, D2D_PHY_Marker, Comp_Marker)
// - 0-cycle combinational read gated by i_r_inc
class async_fifo_sbrx_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(async_fifo_sbrx_scoreboard)

    typedef struct packed {
        logic [DATA_WIDTH-1:0] data;
        logic                  data_marker;
        logic                  d2d_phy_marker;
        logic                  comp_marker;
    } fifo_entry_t;

    uvm_tlm_analysis_fifo#(async_fifo_sbrx_sequence_item) sb_fifo_write;
    uvm_tlm_analysis_fifo#(async_fifo_sbrx_sequence_item) sb_fifo_read;

    int unsigned correct_count;
    int unsigned error_count;
    int unsigned overflow_error_count;
    int unsigned underflow_error_count;
    fifo_entry_t exp_q[$];

    function new(string name = "async_fifo_sbrx_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sb_fifo_write = new("sb_fifo_write", this);
        sb_fifo_read  = new("sb_fifo_read", this);
        correct_count         = 0;
        error_count           = 0;
        overflow_error_count  = 0;
        underflow_error_count = 0;
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);

        fork
            // Write domain monitor stream
            begin
                async_fifo_sbrx_sequence_item write_item;
                forever begin
                    sb_fifo_write.get(write_item);
                    handle_write(write_item);
                end
            end

            // Read domain monitor stream
            begin
                async_fifo_sbrx_sequence_item read_item;
                forever begin
                    sb_fifo_read.get(read_item);
                    handle_read(read_item);
                end
            end
        join
    endtask

    function void handle_write(async_fifo_sbrx_sequence_item item);
        fifo_entry_t entry;

        if (item.sb_sys_rst === 1'b0) begin
            exp_q.delete();
            return;
        end

        if (item.sb_sys_rst === 1'b1 &&
            item.async_fifo_wr_en === 1'b1 &&
            item.async_fifo_full === 1'b0) begin

            if (exp_q.size() >= F_DEPTH) begin
                error_count++;
                overflow_error_count++;
                `uvm_error("ASYNC_FIFO_SBTX_SCOREBOARD",
                    $sformatf("OVERFLOW: DUT accepted write (o_full==0) while behavioral FIFO already has %0d/%0d entries (data=0x%0h)",
                              exp_q.size(), F_DEPTH, item.async_fifo_data_in))
            end

            entry.data           = item.async_fifo_data_in;
            entry.data_marker    = item.i_Data_Marker;
            entry.d2d_phy_marker = item.i_D2D_PHY_Marker;
            entry.comp_marker    = item.i_Comp_Marker;
            exp_q.push_back(entry);

            `uvm_info("SCOREBOARD_WRITE",
                $sformatf("Accepted write: data=0x%0h markers=%0b%0b%0b | q_size=%0d",
                          entry.data, entry.data_marker, entry.d2d_phy_marker, entry.comp_marker,
                          exp_q.size()),
                UVM_HIGH)
        end
    endfunction

    function void handle_read(async_fifo_sbrx_sequence_item item);
        fifo_entry_t exp;
        fifo_entry_t act;

        if (item.sys_rst !== 1'b1) begin
            return;
        end

        // 0-cycle combinational read gated by i_r_inc:
        // When i_r_inc == 0, o_r_data and all 3 markers must be 0.
        if (item.async_fifo_rd_en === 1'b0) begin
            if (item.async_fifo_data_out === '0 &&
                item.o_Data_Marker       === 1'b0 &&
                item.o_D2D_PHY_Marker    === 1'b0 &&
                item.o_Comp_Marker       === 1'b0) begin
                correct_count++;
            end else begin
                error_count++;
                `uvm_error("ASYNC_FIFO_SBTX_SCOREBOARD",
                    $sformatf("Idle read output non-zero when i_r_inc==0: got data=0x%0h markers=%0b%0b%0b",
                              item.async_fifo_data_out,
                              item.o_Data_Marker, item.o_D2D_PHY_Marker, item.o_Comp_Marker))
            end
            return;
        end

        // Accepted read: i_r_inc == 1 && o_empty == 0 (same-cycle data check)
        if (item.async_fifo_rd_en === 1'b1 && item.async_fifo_empty === 1'b0) begin
            if (exp_q.size() == 0) begin
                error_count++;
                underflow_error_count++;
                `uvm_error("ASYNC_FIFO_SBTX_SCOREBOARD",
                    $sformatf("UNDERFLOW: DUT allowed read (o_empty==0) while behavioral FIFO is empty! got data=0x%0h markers=%0b%0b%0b",
                              item.async_fifo_data_out,
                              item.o_Data_Marker, item.o_D2D_PHY_Marker, item.o_Comp_Marker))
                return;
            end

            exp = exp_q.pop_front();
            act.data           = item.async_fifo_data_out;
            act.data_marker    = item.o_Data_Marker;
            act.d2d_phy_marker = item.o_D2D_PHY_Marker;
            act.comp_marker    = item.o_Comp_Marker;

            if (act === exp) begin
                correct_count++;
                `uvm_info("SCOREBOARD_PASS",
                    $sformatf("Read match: data=0x%0h markers=%0b%0b%0b | q_size=%0d",
                              act.data, act.data_marker, act.d2d_phy_marker, act.comp_marker,
                              exp_q.size()),
                    UVM_HIGH)
            end else begin
                error_count++;
                `uvm_error("ASYNC_FIFO_SBTX_SCOREBOARD",
                    $sformatf("Read mismatch: expected data=0x%0h mk=%0b%0b%0b, got data=0x%0h mk=%0b%0b%0b",
                              exp.data, exp.data_marker, exp.d2d_phy_marker, exp.comp_marker,
                              act.data, act.data_marker, act.d2d_phy_marker, act.comp_marker))
            end
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("ASYNC_FIFO_SBTX_SCOREBOARD",
            $sformatf("Summary: correct=%0d | total_errors=%0d (overflow=%0d, underflow=%0d) | remaining_q=%0d",
                      correct_count, error_count, overflow_error_count, underflow_error_count, exp_q.size()),
            UVM_LOW)
    endfunction

endclass

`endif // ASYNC_FIFO_SBRX_SCOREBOARD_SVH
