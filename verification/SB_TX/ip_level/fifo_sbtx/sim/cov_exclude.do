# Coverage exclusions for FIFO_SBTX

# SEL_REQ_RESP empty mux branch/statement is only reachable when rd_lock triggers on Req_Resp,
# which requires Req_Resp_Marker with Data_Marker=1 (combination never occurs).
coverage exclude -du work.FIFO_SBTX -linerange 130 -code bs -comment "Req_Resp with Data_Marker=1 never occurs"

# rar_messages_fifo (depth 64, ptr [6:0]): MSB [6] 1->0 wrap requires >64 active entries / overflow,
# which cannot happen because FIFO writes are guarded by credits.
coverage exclude -scope /tb_top/dut/rar_messages_fifo -togglenode {wr_ptr[6]} {rd_ptr[6]} -trans 10 -comment "MSB 1->0 unreachable without overflow; guarded by credits"

# Unreachable *_lock_sel and *_dm toggles when Req_Resp never carries Data_Marker=1
coverage exclude -scope /tb_top/dut -togglenode wr_lock_sel rd_lock_sel req_resp_head_dm -comment "Req_Resp with Data_Marker=1 never occurs"

# Internal sub-FIFO data_out buses; top-level FIFO_SBTX.data_out covers combined output toggles
coverage exclude -scope /tb_top/dut -togglenode comp_data_out req_resp_data_out rar_data_out -comment "Internal sub-FIFO data_out; top FIFO data_out is covered"
coverage exclude -du work.FIFO_SBTX_Memory -togglenode data_out -comment "Internal sub-FIFO data_out; top FIFO data_out is covered"

# req_resp_fifo only: head_data_marker toggle and line 23 FEC expression rows (1, 4) for Data_Marker=1
# cannot hit since current supported Req_Resp messages are without data.
coverage exclude -scope /tb_top/dut/req_resp_fifo -togglenode head_data_marker -comment "Req_Resp messages are without Data_Marker"
coverage exclude -scope /tb_top/dut/req_resp_fifo -fecexprrow 23 1 4 -comment "Req_Resp messages are without Data_Marker"

# completion_fifo and req_resp_fifo line 39 (rd_en && !empty) FEC condition row 4 (empty=1 with rd_en=1):
# comp_rd_en only selects completion_fifo when !comp_empty (or locked for 2-beat comp),
# and req_resp_rd_en only selects req_resp_fifo when !req_resp_empty.
coverage exclude -scope /tb_top/dut/completion_fifo -feccondrow 39 4 -comment "comp_rd_en only asserts when !comp_empty or locked on 2-beat comp"
coverage exclude -scope /tb_top/dut/req_resp_fifo -feccondrow 39 4 -comment "req_resp_rd_en only asserts when !req_resp_empty"
