onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_top/dut/MB_CLK
add wave -noupdate /tb_top/dut/RST_n
add wave -noupdate /tb_top/dut/Opcode_Synch
add wave -noupdate /tb_top/dut/Start_LTSM_Synch
add wave -noupdate /tb_top/dut/Done_1
add wave -noupdate /tb_top/dut/Done_2
add wave -noupdate /tb_top/dut/Done_3
add wave -noupdate /tb_top/dut/EMPTY
add wave -noupdate /tb_top/dut/EMPTY_2
add wave -noupdate /tb_top/dut/width_degrade_LTSM_Synch
add wave -noupdate /tb_top/dut/VALTRAIN_EN
add wave -noupdate /tb_top/dut/BYTE_MAP_EN
add wave -noupdate /tb_top/dut/PerLaneID_EN
add wave -noupdate /tb_top/dut/PN_EN
add wave -noupdate /tb_top/dut/Scramble_EN
add wave -noupdate /tb_top/dut/SEL_1
add wave -noupdate /tb_top/dut/SEL_2
add wave -noupdate /tb_top/dut/SEL_5
add wave -noupdate /tb_top/dut/End_LTSM
add wave -noupdate /tb_top/dut/RD_EN
add wave -noupdate /tb_top/dut/RD_EN_2
add wave -noupdate /tb_top/dut/current_state
add wave -noupdate /tb_top/dut/next_state
add wave -noupdate /tb_top/dut/LFSR_counter
add wave -noupdate /tb_top/dut/flag
add wave -noupdate /tb_top/dut/flag_LFSR
add wave -noupdate /tb_top/dut/flag_sel
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {134 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {1 ns}
