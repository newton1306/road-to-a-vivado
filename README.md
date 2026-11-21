# Road to A — Nexys A7-100T (VGA 640x480@60Hz)

Single-player 8x8 Block-Blast-style grade-climbing puzzle in Verilog-2001 targeting Digilent Nexys A7-100T (`xc7a100tcsg324-1`).

## Features
- **Grade Progression (F -> D -> C -> B -> A -> WIN at 2000 pts):** Journey bar to the Professor on VGA + `LED[4:0]`.
- **Block Blast 3D Graphics:** 2-stage pipelined VGA renderer backed by BRAM ROMs (`rtl/ui_text_rom.mem`, `rtl/sprite_rom.mem`), bold `6x11` font (`rtl/font_rom.v`), 3D beveled jewel tiles, centered tray shapes, icy crystal overlays, bomb sprite with live countdown digit, visual `SW[3:0]` quiz switches, and Professor + Trophy WIN screen.
- **Hazards & Stretch Goals:**
  - Grade D/B/A: 20s move timer (`-20` timeout penalty, clamped to grade floor) + 40s Freeze (3 random cells via TDM 64-step `freeze_ctrl`, melting re-runs line clear).
  - Grade C/B/A: Bomb (8-move countdown; clear line to defuse `+50`; explode at 0 clears row/col and opens 15s Logic Quiz for `+30` or grade demotion).
  - Grade A stretch: 90-degree clockwise board + bomb rotation every 40s (3s visual warning), `LED16_R` bomb warning (`<= 2` moves), and PWM mono audio SFX (`AUD_PWM` / `AUD_SD`, mute via `SW[11]`).

## Verification (Vivado 2024.2)
- **Simulation:** `powershell -ExecutionPolicy Bypass -File scripts/run_xsim_tests.ps1` -> **23/23 PASS** (`xvlog`/`xelab`/`xsim`, including full end-to-end `tb_game_full` without `force` bypasses).
- **Visual Audit:** Curated 640x480 captures in `sim/screen_start.png`, `sim/screen_play.png`, `sim/screen_quiz.png`, `sim/screen_over.png`, `sim/screen_win.png`.
- **Hardware Build (2-Phase Low-Memory Flow):**
  1. `vivado -mode batch -source scripts/synth_checkpoint.tcl -nojournal -nolog`
  2. `vivado -mode batch -source scripts/impl_only.tcl -nojournal -nolog`
  3. Program board: `vivado -mode batch -source scripts/program.tcl -nojournal -nolog`
