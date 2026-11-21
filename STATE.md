# STATE.md

- Updated: 2026-11-21 (Final renderer polish + Vivado 2024.2 rebuild + Nexys A7-100T JTAG flash)
- Phase: DONE & FLASHED (All promised features + all 3 stretch goals + full bug-fix & Block Blast visual overhaul)
- Last completed:
  - Fixed `renderer.v` row-17 alert column guard (`cc1 < 24`) so `SW1-0: TRAY` stays white during Grade A rotation warning (`sim/screen_gradeA_warn.png` verified).
  - Updated `scripts/program.tcl` to open `[lindex [get_hw_targets] 0]` directly.
  - Verification THIS session: `scripts/run_xsim_tests.ps1` -> 23/23 PASS; all 6 curated 640x480 screens (`sim/screen_*.png`) visually audited; Vivado 2024.2 2-phase build (`synth_checkpoint.tcl` + `impl_only.tcl`) -> `0` errors, `0` critical warnings, `0` latches, `WNS = +16.269 ns`, `TNS = 0.000 ns`, `build/top.bit` generated.
  - Flashed `build/top.bit` onto connected Nexys A7-100T (`localhost:3121/xilinx_tcf/Digilent/210292C0AE1AA`) via `scripts/program.tcl` (`PROGRAMMED: D:/vivado_pj/(GAME) Road to A/build/top.bit`).
- NEXT STEP: Verify VGA monitor visual output, 7-segment display, buttons/switches, and 3.5mm audio SFX on the live board.
- In-progress: none
- Failing tests: none
- Blockers: none
- Last flash-ready tag: flash-m8
- Hardware output check: On-monitor VGA / 7-segment / speaker audio NOT VERIFIED visually by agent (board is programmed and running).
