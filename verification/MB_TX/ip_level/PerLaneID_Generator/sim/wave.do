onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_top/PerLaneID_Generator_if_inst/MB_CLK
add wave -noupdate /tb_top/PerLaneID_Generator_if_inst/PerLaneID_EN
add wave -noupdate /tb_top/PerLaneID_Generator_if_inst/width_degrade_LTSM_Synch
add wave -noupdate /tb_top/PerLaneID_Generator_if_inst/Lanes
add wave -noupdate /tb_top/PerLaneID_Generator_if_inst/Valid
add wave -noupdate /tb_top/PerLaneID_Generator_if_inst/VLD_SER_EN
add wave -noupdate /tb_top/PerLaneID_Generator_if_inst/LANE_SER_EN
add wave -noupdate /tb_top/PerLaneID_Generator_if_inst/Done_3
add wave -noupdate -radix unsigned /tb_top/dut/byte_count
add wave -noupdate /tb_top/dut/byte_position
add wave -noupdate -radix unsigned /tb_top/dut/iteration_count
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {4093000 ps} 0}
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
WaveRestoreZoom {4078892 ps} {4139108 ps}
