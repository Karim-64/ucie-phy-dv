vlib work

# 1. Compile RTL with code coverage enabled
vlog ../RTL/*.sv +cover

# 2. Compile UVM package, interface, and testbench
#    (the package includes the base test, all sequences, and all tests)
vlog +incdir+../ ../packages/Byte_Mapper_pkg.sv ../interfaces/Byte_Mapper_if.sv ../tb/tb_top.sv

# ---------------------------------------------------------------------------
# TEST SELECTION
# ---------------------------------------------------------------------------
# Choose which test to run by editing TEST_NAME below. The value is passed to
# the simulator with +UVM_TESTNAME, so only the selected test runs.
#
# You can also override it on the command line, e.g.:
#   vsim ... +UVM_TESTNAME=Byte_Mapper_test_full_width ...
#
# Available tests (all extend Byte_Mapper_base_test; pick one via TEST_NAME):
#   Byte_Mapper_base_test                        Base test - runs disabled-width sequence
#   Byte_Mapper_test_idle_and_start_test         BM-01_TC01 Idle outputs & idle-to-active start (Very High)
#   Byte_Mapper_test_disabled_lanes_test         BM-02_TC01 Disabled Lanes Width=00 (Very High)
#   Byte_Mapper_test_full_width_mapping_test     BM-03_TC01 Full Width Mapping width=11 (Very High)
#   Byte_Mapper_test_half_width_mapping_test     BM-04_TC01 Half Width Mapping 01/10 (Very High)
#   Byte_Mapper_test_control_signals_test        BM-05_TC01 Control Signal Timing (Very High)
#   Byte_Mapper_test_mid_chunk_change_test       BM-06_TC01 Mid-Processing: data change/EN drop/width change (Very High)
#   Byte_Mapper_test_back_to_back_chunks_test    BM-07_TC01 Chunk Sequencing & Back-to-Back (High)
#   Byte_Mapper_test_integrity_and_invariants_test BM-08_TC01 Byte conservation, invariants, power-up & re-arm (Very High)
#   Byte_Mapper_test_controller_integration_test     BM-08_TC02 Controller handshake (High)
# ---------------------------------------------------------------------------
set TEST_NAME "Byte_Mapper_test_idle_and_start_test"

# 4. Elaborate and simulate
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all +UVM_TESTNAME=$TEST_NAME -onfinish stop

run 0
add wave -divider {Byte_Mapper}
add wave -position insertpoint \
-label MB_CLK        sim:/tb_top/dut/MB_CLK \
-label BYTE_MAP_EN   sim:/tb_top/dut/BYTE_MAP_EN \
-label WIDTH         sim:/tb_top/dut/width_degrade_LTSM_Synch \
-label lp_data       sim:/tb_top/dut/lp_data_Synch \
-label Lanes         sim:/tb_top/dut/Lanes \
-label Valid         sim:/tb_top/dut/Valid \
-label VLD_SER_EN    sim:/tb_top/dut/VLD_SER_EN \
-label LANE_SER_EN   sim:/tb_top/dut/LANE_SER_EN \
-label Done_2        sim:/tb_top/dut/Done_2 \
-label byte_index    sim:/tb_top/dut/byte_index \
-label counter       sim:/tb_top/dut/counter \
-label flag          sim:/tb_top/dut/flag \
-label flag_2        sim:/tb_top/dut/flag_2 \
-label lp_data_reg   sim:/tb_top/dut/lp_data_reg
run -all

coverage exclude -du Byte_Mapper -togglenode {Valid[4]}
coverage exclude -du Byte_Mapper -togglenode {Valid[5]}
coverage exclude -du Byte_Mapper -togglenode {Valid[6]}
coverage exclude -du Byte_Mapper -togglenode {Valid[7]}
coverage exclude -du Byte_Mapper -togglenode {byte_index[0]}
coverage exclude -du Byte_Mapper -togglenode {byte_index[1]}
coverage exclude -du Byte_Mapper -togglenode {byte_index[2]}

coverage exclude -src ../RTL/Byte_Mapper.sv -allfalse -line 45 -code b

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
coverage save Byte_Mapper_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.Byte_Mapper -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

# Detailed breakdown to file: DUT code coverage first, then covergroups appended
coverage report -output coverage_detailed_report.txt -details -du=work.Byte_Mapper -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

quit
