# RTL — Valid_Checker_MBRX

Design files for the Main-Band receive Valid Lane checker.

| File | Role |
|---|---|
| `Valid_Checker_MBRX.sv` | DUT |
| `Universal_pkg.sv` | Shared types/constants (`LTSM_states`, `Valid_Frame`, iteration counts, width encodings) |
| `Valid_Checker_MBRX_assertions.sv` | SVA checker + `bind Valid_Checker_MBRX ... (.*)` |

Full interface, behavior, UCIe section mapping, and test coverage: see **[../README.md](../README.md)**.
