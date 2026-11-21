# TASKS.md

FLASH-FIRST order. Status: [ ] todo, [~] in progress/blocked, [x] done+PASS.

## M0 bring-up (tag flash-m0) — DONE
- [x] top — rtl/top.v, tb/tb_top.v — deps: clk_gen, vga_sync, input_conditioner, tick_gen
- [x] clk_gen — rtl/clk_gen.v, tb/tb_clk_gen.v — deps: none (stand-in /4 divider; log [YOU])
- [x] tick_gen — rtl/tick_gen.v, tb/tb_tick_gen.v — deps: none
- [x] input_conditioner — rtl/input_conditioner.v, tb/tb_input_conditioner.v — deps: none
- [x] vga_sync — rtl/vga_sync.v, tb/tb_vga_sync.v — deps: none
- [x] constraints/nexys_a7.xdc + docs/CONTROLS.md consistent with top

## M1 base game (tag flash-m1)
- [x] board_reg — rtl/board_reg.v, tb/tb_board_reg.v — deps: none
- [x] shape_rom — rtl/shape_rom.v, tb/tb_shape_rom.v — deps: none
- [x] placement_check — rtl/placement_check.v, tb/tb_placement_check.v — deps: board_reg encoding
- [x] line_clear — rtl/line_clear.v, tb/tb_line_clear.v — deps: board_reg encoding
- [x] score_unit — rtl/score_unit.v, tb/tb_score_unit.v — deps: none
- [x] game_ctrl — rtl/game_ctrl.v, tb/tb_game_ctrl.v — deps: board_reg, placement_check, line_clear, score_unit, level_ctrl
- [x] renderer (+font_rom, text_layer) — rtl/renderer.v, rtl/font_rom.v, rtl/text_layer.v, tb/tb_renderer.v — deps: vga_sync, board state
- [x] bin2bcd — rtl/bin2bcd.v, tb/tb_bin2bcd.v — deps: none
- [x] seg7_driver — rtl/seg7_driver.v, tb/tb_seg7_driver.v — deps: bin2bcd

## M2 grades/timers (tag flash-m2)
- [x] level_ctrl — rtl/level_ctrl.v, tb/tb_level_ctrl.v — deps: none
- [x] sec_timer — rtl/sec_timer.v, tb/tb_sec_timer.v — deps: tick_gen
- [x] lfsr16 — rtl/lfsr16.v, tb/tb_lfsr16.v — deps: none
- [x] move timer + journey bar + LEDs integration — deps: game_ctrl, level_ctrl, renderer, top

## M3 freeze (tag flash-m3)
- [x] freeze_ctrl — rtl/freeze_ctrl.v, tb/tb_freeze_ctrl.v — deps: lfsr16, sec_timer

## M4 bomb + quiz (tag flash-m4)
- [x] bomb_ctrl — rtl/bomb_ctrl.v, tb/tb_bomb_ctrl.v — deps: lfsr16
- [x] quiz_gen — rtl/quiz_gen.v, tb/tb_quiz_gen.v — deps: lfsr16, sec_timer
- [x] quiz screen integration — deps: renderer, text_layer, game_ctrl

## M5 win/gameover/polish (tag flash-m5)
- [x] WIN/GAME_OVER screens — deps: renderer, game_ctrl
- [x] tb/tb_game_full.v (full game F→D→C→B→A→WIN, bomb right+wrong, ice melt, GAME_OVER, fast ticks)
- [x] README.md

## Post-M5 START/reset/UI (tag flash-m6) — DONE
- [x] START screen (state 13) + grade relatch — game_ctrl, level_ctrl, renderer, text_layer
- [x] board clears on restart (2-cycle INIT) — game_ctrl, top, tb_game_full scenario 7
- [x] CPU_RESETN (C12) + SW[15] reset — top, constraints/nexys_a7.xdc, tb_top
- [x] generated big text + renderer overhaul — rtl/head_text.v, scripts/gen_head_text.py, scripts/gen_text_layer.py, tb_head_text, tb_renderer
- [x] suite 24/24, Vivado build, SRAM flash (verified THIS session)

## M6 stretch (only if all above PASS) — NOT STARTED
- [ ] rotate90 — rtl/rotate90.v, tb/tb_rotate90.v
- [ ] LD16 warning LED, PWM audio
