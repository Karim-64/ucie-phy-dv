`ifndef ASYNC_FIFO_SBRX_REGRESSION_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_REGRESSION_SEQUENCE_SVH

class async_fifo_sbrx_regression_sequence extends async_fifo_sbrx_base_sequence;

    `uvm_object_utils(async_fifo_sbrx_regression_sequence)

    function new(string name = "async_fifo_sbrx_regression_sequence");
        super.new(name);
    endfunction

    task body();
        async_fifo_sbrx_reset_sequence          rst_seq;
        async_fifo_sbrx_write_iface_sequence    wr_seq;
        async_fifo_sbrx_read_iface_sequence     rd_seq;
        async_fifo_sbrx_flags_sequence          flg_seq;
        async_fifo_sbrx_data_integrity_sequence dat_seq;
        async_fifo_sbrx_flow_control_sequence   fc_seq;
        async_fifo_sbrx_wrap_around_sequence    wrp_seq;
        async_fifo_sbrx_ovf_udf_sequence        ovf_seq;
        async_fifo_sbrx_signoff_sequence        sig_seq;

        rst_seq = async_fifo_sbrx_reset_sequence::type_id::create("rst_seq");
        wr_seq  = async_fifo_sbrx_write_iface_sequence::type_id::create("wr_seq");
        rd_seq  = async_fifo_sbrx_read_iface_sequence::type_id::create("rd_seq");
        flg_seq = async_fifo_sbrx_flags_sequence::type_id::create("flg_seq");
        dat_seq = async_fifo_sbrx_data_integrity_sequence::type_id::create("dat_seq");
        fc_seq  = async_fifo_sbrx_flow_control_sequence::type_id::create("fc_seq");
        wrp_seq = async_fifo_sbrx_wrap_around_sequence::type_id::create("wrp_seq");
        ovf_seq = async_fifo_sbrx_ovf_udf_sequence::type_id::create("ovf_seq");
        sig_seq = async_fifo_sbrx_signoff_sequence::type_id::create("sig_seq");

        rst_seq.start(p_sequencer);
        wr_seq.start(p_sequencer);
        rd_seq.start(p_sequencer);
        flg_seq.start(p_sequencer);
        dat_seq.start(p_sequencer);
        fc_seq.start(p_sequencer);
        wrp_seq.start(p_sequencer);
        ovf_seq.start(p_sequencer);
        sig_seq.start(p_sequencer);
    endtask

endclass
`endif // ASYNC_FIFO_SBRX_REGRESSION_SEQUENCE_SVH
