# QuestaSim Code Coverage Exclusions for Decoder_SBTX

# 1. Line 61: Format_Comp case(opcode) implicit default (only called with the 3 completion opcodes)
coverage exclude -du Decoder_SBTX -linerange 61 -code b

# 2. Line 145: ((~DST_ID_MSB & Reg_Acc_Marker_Out) & Data_Marker_Out) with Reg_Acc_Marker_Out=0,
# all non-RAR packets have DST_ID_MSB == 1, so ~DST_ID_MSB && !Reg_Acc_Marker_Out && Data_Marker_Out is unreachable
coverage exclude -du Decoder_SBTX -linerange 145 -code c
coverage exclude -du Decoder_SBTX -linerange 145 -code e

# 3. Lines 171 & 233: (state == ACTIVE & ~Progress_Stop) when state != ACTIVE
coverage exclude -du Decoder_SBTX -linerange 171 -code c
coverage exclude -du Decoder_SBTX -linerange 233 -code c

# 4. FSM transition: Unsupported_Request_Header -> IDLE, since fsm passes through Unsupported_Request_Data regardless data_marker_out.
coverage exclude -du Decoder_SBTX -ftrans current_state Unsupported_Request_Header->IDLE
