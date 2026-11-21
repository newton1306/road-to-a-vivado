# TASKS.md

FLASH-FIRST order. Status: [ ] todo, [~] in progress/blocked, [x] done+PASS.

## M0-M5 + Post-M5 + Full Windows Revision (ALL COMPLETE)
- [x] `clk_gen` — real `MMCME2_BASE` + `BUFG` in synthesis (keeps VGA locked on reset), `/4` in sim (`tb_clk_gen.v` PASS)
- [x] `tick_gen` — 1 Hz tick (`TICK_CYCLES=25000000` board / `10` sim, `tb_tick_gen.v` PASS)
- [x] `input_conditioner` — glitch-proof stability debouncer + 2-FF sync (`tb_input_conditioner.v` PASS)
- [x] `vga_sync` — 640x480@60Hz timing (`tb_vga_sync.v` PASS)
- [x] `board_reg`, `shape_rom`, `placement_check`, `line_clear` — 3D color palette, bounding box centering, `blocked_by_ice`, `rotate_en` (`PASS`)
- [x] `level_ctrl`, `score_unit`, `sec_timer`, `lfsr16` — 0 latches, clamped `start_grade`, free-running LFSR during play (`PASS`)
- [x] `freeze_ctrl` — TDM 64-step sequential scanner (`0` latch, `WNS > 0`, `tb_freeze_ctrl.v` PASS)
- [x] `bomb_ctrl`, `quiz_gen` — fixed last-move defuse (+50), explosion pulse, 15s quiz timeout, 90-deg bomb rotation (`PASS`)
- [x] `game_ctrl` — 17-state FSM with proper 2-cycle registered handshakes, `S_MELT` reload, `final_grade` latch, `S_ROTATE` (`PASS`)
- [x] `renderer` + `font_rom` + BRAM `.mem` assets (`scripts/gen_assets.py`) — 2-stage pipelined Block Blast 3D graphics + pixel-art sprites (`PASS` + visual audit of all 5 screens)
- [x] `bin2bcd`, `seg7_driver` — fixed `AN[7:0]` digit order + `DIV=25000` (`PASS`)
- [x] `audio_sfx` — PWM mono sound effects + `SW[11]` mute (`tb_audio_sfx.v` PASS)
- [x] `top`, `constraints/nexys_a7.xdc`, `scripts/synth_checkpoint.tcl`, `scripts/impl_only.tcl`, `scripts/program.tcl` — `LD16_R` bomb warning, `AUD_PWM`/`AUD_SD`, `set_false_path` (`tb_top.v` & `tb_game_full.v` PASS)
