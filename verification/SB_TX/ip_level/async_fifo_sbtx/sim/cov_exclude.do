# QuestaSim Coverage Exclusion Script for Async_fifo_SBTX
# Excludes module-scope 32-bit integer for-loop iterators (not hardware registers;
# they only increment in zero simulation time inside procedural loops).

coverage exclude -togglenode /tb_top/dut/u_fifo_mem/i -comment "32-bit integer for-loop iterator in fifo_mem_SBTX (not hardware)"
coverage exclude -togglenode /tb_top/dut/R_P_SYNC/i   -comment "32-bit integer for-loop iterator in BIT_SYNC_SBTX (not hardware)"
coverage exclude -togglenode /tb_top/dut/R_P_SYNC/j   -comment "32-bit integer for-loop iterator in BIT_SYNC_SBTX (not hardware)"
coverage exclude -togglenode /tb_top/dut/W_P_SYNC/i   -comment "32-bit integer for-loop iterator in BIT_SYNC_SBTX (not hardware)"
coverage exclude -togglenode /tb_top/dut/W_P_SYNC/j   -comment "32-bit integer for-loop iterator in BIT_SYNC_SBTX (not hardware)"
