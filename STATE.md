# STATE.md

- Updated: 2026-11-21 (Primary USB Mouse Drag-and-Drop + SW[15:11] Demo Cheats + CPU_RESETN only + Flash)
- Phase: DONE & FLASHED (Mouse drag-and-drop primary controls + demo cheat switches F..A + Vivado 2024.2 rebuild & JTAG flash)
- Last completed:
  - Added `rtl/ps2_mouse.v` (`PS2_CLK` F4, `PS2_DATA` B2 with PULLUP & open-drain `0xF4` Boot-HID init) + `tb/tb_ps2_mouse.v`.
  - Updated `rtl/game_ctrl.v` & `rtl/renderer.v` for primary tray-to-board drag-and-drop (`32x32` floating block under crisp arrow cursor + snapped live green/red ghost), mouse click START/OVER/WIN, clickable visual quiz switches & SUBMIT pill, and `demo_jump` handling (`quiz_gen.clear` added).
  - Updated `rtl/top.v`, `constraints/nexys_a7.xdc`, `scripts/gen_assets.py` (regenerated `rtl/ui_text_rom.mem` & `rtl/font_rom.v`), `docs/CONTROLS.md`, `docs/INTERFACES.md`: removed `SW[15]` reset (`CPU_RESETN` only), mapped `SW[15:11]` to Demo Cheat Stage F..A (`F=SW15, D=SW14, C=SW13, B=SW12, A=SW11`), moved audio mute to `SW[10]`.
  - Verification THIS session: `scripts/run_xsim_tests.ps1` -> **24/24 PASS** (`tb_ps2_mouse`, `tb_quiz_gen`, `tb_game_ctrl`, `tb_renderer`, `tb_top`, `tb_game_full` all PASS with drag-and-drop + demo jump coverage); all 5 rendered 640x480 screens (`sim/screen_*.png`) visually audited; Vivado 2024.2 2-phase build -> `0` errors, `0` critical warnings, `0` latches, `WNS = +17.362 ns`, `TNS = 0.000 ns`, `WHS = +0.104 ns`, `build/top.bit` generated.
- NEXT STEP: Test USB optical mouse drag-and-drop & `SW[15:11]` demo switches on live VGA monitor + board.
- In-progress: none
- Failing tests: none
- Blockers: none
- Last flash-ready tag: flash-m9
- Hardware output check: On-monitor VGA / live USB mouse / 7-segment / speaker audio NOT VERIFIED visually by agent.
