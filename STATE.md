# STATE.md

- Updated: 2026-11-21 (Block Blast Clear/Predict FX, Goose/PPeem Cutscenes, Legend Fix + Flash)
- Phase: DONE & FLASHED (`v3.0.0` tagged/pushed on GitHub + `flash-m11` FX/Cutscenes verified & flashed)
- Last completed:
  - Saved & pushed commit `3dee908` as `v3.0.0` to `origin` (`newton1306/road-to-a-vivado`) prior to feature edits.
  - Added anticipated line-clear neon aura glow (`u_pred_lc` in `top.v` -> `pred_clear_mask` in `renderer.v`) while hovering a fitting block, plus `S_CLEAR_FX (5'd17)` (~0.44 s pulsing flash + shrinking block dissolve with corner sparkles before `clear_en`).
  - Added `goose32` (`image_source/goose.jpg`), `ppeem64` (`image_source/ppeem.jpg`), and `club32` 5-bit palette pixel art to `rtl/sprite_rom.mem` (`16384 x 5b` BRAM). `goose` idles bottom-left and `ppeem` bottom-right during `PLAY`.
  - Added `S_CUTSCENE (5'd18)` (~2.2 s) triggered on Grade Promotion (`goose` flies to center with golden aura/beam + `+50` bonus) and Quiz Demotion (`ppeem` flies to center swinging wooden club smash + floor score cut + starburst), with center modal banner and live score counter transform.
  - Fixed right-side `LEGEND` icons (`ICE CELL`, `GREEN GHOST`, `RED GHOST`) to match the real in-game frosted overlay and low-opacity checkerboard dithered ghost previews.
  - Verification THIS session: `scripts/run_xsim_tests.ps1` -> **24/24 PASS** (`tb_game_ctrl`, `tb_game_full`, `tb_renderer`, `tb_top` all PASS); rendered PNGs (`sim/new_play.png`, `sim/new_clearfx.png`, `sim/new_promote.png`, `sim/new_demote.png`) visually inspected; Vivado 2024.2 2-phase build -> `0` errors, `0` critical warnings, `0` latches (`7985` LUTs, `1470` FFs), `WNS = +11.415 ns`, `TNS = 0.000 ns`, `WHS = +0.129 ns`; `scripts/program.tcl` programmed `build/top.bit` onto `localhost:3121/xilinx_tcf/Digilent/210292C0AE1AA`.
- NEXT STEP: Test live VGA monitor, mouse/keyboard drag-and-drop, predicted clear glow, clear dissolve, Legend icons, and Goose/PPeem cutscenes on the flashed board.
- In-progress: none
- Failing tests: none
- Blockers: none
- Last flash-ready tag: flash-m11
- Hardware output check: On-monitor VGA / live USB mouse or keyboard / 7-segment / speaker audio NOT VERIFIED visually by agent.
