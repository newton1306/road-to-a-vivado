# STATE.md

- Updated: 2026-11-21 (Windows Vivado 2024.2 full revision + Block Blast UI + stretch goals)
- Phase: DONE (All promised features + all 3 stretch goals + full bug-fix & visual overhaul)
- Last completed:
  - Fixed all Mac-branch hardware bugs: 2-cycle registered handshakes in `game_ctrl.v` (fixing 0-pt line clear & missed defuse), `bomb_ctrl.v` explosion/defuse/full-board/rotation fixes, `game_ctrl.v` `S_MELT` infinite loop & `final_grade` latch, `quiz_gen.v` 15s timeout, `seg7_driver.v` `AN[7:0]` order + `DIV=25000`, `clk_gen.v` `MMCME2_BASE` + `BUFG` + 3-FF reset sync, `input_conditioner.v` stability debounce, `level_ctrl.v` 0-latch clamp, `freeze_ctrl.v` TDM 64-step micro-FSM.
  - Upgraded VGA graphics to Block Blast 3D arcade UI (`scripts/gen_assets.py` -> `rtl/ui_text_rom.mem`, `rtl/sprite_rom.mem`, bold `6x11` `rtl/font_rom.v`, 2-stage pipelined `rtl/renderer.v`) with 3D beveled tiles, centered tray shapes, frosted ice overlay, bomb sprite + countdown digit, visual `SW[3:0]` quiz switches, and Professor + Trophy WIN screen.
  - Added all 3 stretch goals: Grade A 90-deg CW rotation every 40s (`S_ROTATE`), `LED16_R` bomb warning (`<= 2` moves), and `audio_sfx.v` PWM mono audio (`AUD_PWM`/`AUD_SD`, mute via `SW[11]`).
  - Verification THIS session: `scripts/run_xsim_tests.ps1` -> 23/23 PASS (including non-forced `tb_game_full`); curated 640x480 screenshots in `sim/screen_*.png` visually audited; Vivado 2024.2 2-phase build (`synth_checkpoint.tcl` + `impl_only.tcl`) -> `0` errors, `0` critical warnings, `0` latches, `WNS = +17.374 ns`, `TNS = 0.000 ns`, `build/top.bit` generated.
- NEXT STEP: Connect Nexys A7-100T + VGA monitor (+ optional 3.5mm speaker), run `vivado -mode batch -source scripts/program.tcl`, and play/verify on hardware.
- In-progress: none
- Failing tests: none
- Blockers: none
- Last flash-ready tag: flash-m7
- Hardware flashing: NOT VERIFIED on physical board this session (bitstream `build/top.bit` is built and ready; board not plugged in here).
