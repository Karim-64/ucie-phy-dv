# WR_Control_SBTX Output Markers

All classification markers in `WR_Control_SBTX` are asserted only on the **header** output cycle when `FIFO_WR = 1` and `UIE = 0`. They remain `0` on data payload cycles and on errored/dropped packets.

| Output Marker | Asserted (`1`) For | What It Indicates |
| :--- | :--- | :--- |
| **`Data_Marker`** | `Memory_Write_32b`, `Memory_Write_64b`, `Configuration_Write_32b`, `Configuration_Write_64b`, `Completion_With_32b_Data`, `Completion_With_64b_Data`, `Message_With_64b_Data` | The current 64-bit header is a **4-phase (data-bearing)** packet and will be followed by a 64-bit Data payload write on the next cycle. |
| **`Reg_Acc_Marker`** | `Memory_Read_32b`, `Memory_Read_64b`, `Configuration_Read_32b`, `Configuration_Read_64b`, `Memory_Write_32b`, `Memory_Write_64b`, `Configuration_Write_32b`, `Configuration_Write_64b` | The packet is a **Register Access Request (RAR)** (Memory or Configuration Read/Write). |
| **`Reg_Acc_Data_Marker`** | `Memory_Read_64b`, `Configuration_Read_64b` | The packet is a **64-bit Register Access Read** (expects a 64-bit data completion). Remains `0` for 32-bit Reads and all Writes. |
| **`Comp_Marker`** | `Completion_Without_Data`, `Completion_With_32b_Data`, `Completion_With_64b_Data` | The packet is a **Completion** (with or without data). |
| **`Req_Resp_Marker`** | `Message_Without_Data` with any of the 22 Req/Resp `msgcode_e` codes (`lnkmgmt_*`, `lnkmgmnt_adp*`, `ParityFeature*`, `req/resp_tests`, `req/resp_sb`, `req/resp_MBINIT`, `req/resp_MBTRAIN`, `PHYRETRAIN_*`, `RECAL_*`, `TRAINERROR_*`) | The packet is a **Request or Response Sideband Message** (without data). Remains `0` for non-Req/Resp messages and `Message_With_64b_Data`. |
