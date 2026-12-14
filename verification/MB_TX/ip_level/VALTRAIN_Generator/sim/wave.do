onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_top/dut/MB_CLK
add wave -noupdate /tb_top/dut/VALTRAIN_EN
add wave -noupdate /tb_top/dut/Valid
add wave -noupdate /tb_top/dut/VLD_SER_EN
add wave -noupdate /tb_top/dut/Done_1
add wave -noupdate /tb_top/dut/byte_count
add wave -noupdate /tb_top/dut/iteration_count
add wave -noupdate /tb_top/dut/flag
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {207016339 ps} 0}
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
WaveRestoreZoom {207007 ns} {207093537 ps}
