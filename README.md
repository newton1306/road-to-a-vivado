# Road to A — Nexys A7-100T (VGA 640x480@60Hz)

Single-player 8x8 block puzzle. Start at grade F, climb to A (2000 points to win); each grade adds a hazard.

**v1.0.0** — START screen with title/instructions, big headings, rounded UI, hardware reset button (`CPU_RESETN`), board clears on restart, grade relatched from `SW[14:12]`.

## For agents / continuing work
- `AGENTS.md` is the canonical repo rulebook (read first).
- `.cursor/rules/project.mdc`, `.github/copilot-instructions.md`, `CLAUDE.md`, `GEMINI.md` carry the same context for other agents.
- `docs/for-agent-brief/` is the READ-ONLY spec + mockups. `docs/INTERFACES.md` is the frozen port/encoding reference. `STATE.md` / `TASKS.md` / `DECISIONS.md` are the memory.

## Files
- `rtl/` — hand-written Verilog-2001 sources (top, clk_gen, tick_gen, input_conditioner, vga_sync, game_ctrl, level_ctrl, score_unit, board_reg, shape_rom, placement_check, line_clear, freeze_ctrl, bomb_ctrl, quiz_gen, sec_timer, lfsr16, renderer, font_rom, text_layer, head_text, bin2bcd, seg7_driver).
- `tb/` — one self-checking testbench per module (`tb_<module>.v`) plus `tb_game_full.v` (24 total).
- `constraints/nexys_a7.xdc` — pins from official Digilent Nexys-A7-100T-Master.xdc.
- `scripts/run_tests.sh` — Icarus suite (prints one `PASS/FAIL <module>` line per tb).
- `scripts/build.tcl` — Vivado non-project batch build -> `build/top.bit`.
- `scripts/program.tcl` — JTAG programming of `build/top.bit`.
- `scripts/gen_head_text.py`, `scripts/gen_text_layer.py` — regenerate `rtl/head_text.v` / `rtl/text_layer.v` after editing text.
- `docs/CONTROLS.md` — current controls/how-to-play.

## Simulation
Icarus Verilog is built locally at `$HOME/.local/iverilog/bin` (iverilog 14.0 devel).
```
bash scripts/run_tests.sh
```
Expected: one `PASS <module>` line for all 24 testbenches, exit 0. `tb_game_full` uses fast ticks (`TICK_CYCLES=10`, `DEBOUNCE_CYCLES=4`) and covers F->D->C->B->A->WIN, bomb explosion + quiz right/wrong, ice melt, GAME OVER, and restart-after-game-over (board clear + grade relatch).

## Vivado build / flash
Vivado is available via the Docker wrapper `/Users/preaw/Documents/Preaw_Project-NT/vivado.sh` (verified 2026-11-21: 0 errors, 0 critical warnings, WNS=8.316ns; bitstream flashed to SRAM).
```
cd /Users/preaw/Documents/Preaw_Project-NT && ./vivado.sh -mode batch -source "Road to A (vivado game)/scripts/build.tcl" -nojournal -nolog
/opt/homebrew/bin/openFPGALoader -b nexys_a7_100 "Road to A (vivado game)/build/top.bit"
```
`build.tcl` reads all `rtl/*.v`, uses `-top top -part xc7a100tcsg324-1`, writes `build/top.bit`.

## Controls (current)
- `CPU_RESETN` (red CPU RESET button) or `SW[15]` high: reset to the START screen. `rst_n = CPU_RESETN & ~SW[15]`.
- `SW[14:12]`: start grade latched on start (000 F, 001 D, 010 C, 011 B, 100 A).
- `SW[1:0]`: tray slot (00/01/10, 11 none). `SW[3:0]`: quiz answer during quiz.
- BTNU/D/L/R: move cursor. BTNC: start from START / place / submit quiz / back to START after GAME OVER or WIN.

## Outputs
- VGA: START, PLAY (score, journey bar, status panel, legend, 3-slot tray, board with ghost/ice/bomb), QUIZ (big binary question + timer), GAME OVER and WIN panels.
- 7-seg: digits 7-6 move timer, digit 5 grade letter (F,d,C,b,A), digit 4 bomb count (blank if none), digits 3-0 score.
- LED[4:0] grade progress, LED[13] ice, LED[14] bomb, LED[15] GAME OVER (on) / WIN (blink).

## NOT VERIFIED
- On-monitor look and physical controls (bitstream loaded; offscreen PNG dumps of all 5 screens were inspected by the agent).
- SRAM flash is volatile; reflash after power cycle.
- clk_gen is a behavioural /4 divider stand-in; replace with the LAB10 MMCM version if the lab build requires it (see DECISIONS.md).
- Stretch goals (rotate90, LD16 warning, PWM audio) not implemented.
