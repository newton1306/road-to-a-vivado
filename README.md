# Road to A — Nexys A7-100T (VGA 640x480@60Hz)

Single-player 8x8 block puzzle. Start at grade F, climb to A (2000 points to win). Each grade adds a hazard.

## Files
- `rtl/` — hand-written Verilog-2001 sources (top, clk_gen, tick_gen, input_conditioner, vga_sync, game_ctrl, level_ctrl, score_unit, board_reg, shape_rom, placement_check, line_clear, freeze_ctrl, bomb_ctrl, quiz_gen, sec_timer, lfsr16, renderer, font_rom, text_layer, bin2bcd, seg7_driver).
- `tb/` — one self-checking testbench per module (`tb_<module>.v`) plus `tb_game_full.v`.
- `constraints/nexys_a7.xdc` — pins from official Digilent Nexys-A7-100T-Master.xdc.
- `scripts/run_tests.sh` — Icarus suite (prints one `PASS/FAIL <module>` line per tb).
- `scripts/build.tcl` — Vivado non-project batch build → `build/top.bit` + `sim/timing.rpt`.
- `scripts/program.tcl` — JTAG programming of `build/top.bit`.
- `docs/CONTROLS.md` — current controls/how-to-play. `docs/INTERFACES.md` — frozen module ports/encodings.
- `DECISIONS.md` — spec ambiguities resolved. `STATE.md` / `TASKS.md` — progress/memory.

## Simulation
Icarus Verilog is built locally at `$HOME/.local/iverilog/bin` (iverilog 14.0 devel).
```
bash scripts/run_tests.sh
```
Expected: one `PASS <module>` line for all 23 testbenches, exit 0. `tb_game_full` uses fast ticks (`TICK_CYCLES=10`, `DEBOUNCE_CYCLES=4`) and covers F→D→C→B→A→WIN, bomb explosion + quiz right/wrong, ice melt, GAME OVER.

## Vivado build / flash
Vivado is available via the Docker wrapper `/Users/preaw/Documents/Preaw_Project-NT/vivado.sh` (verified 2026-11-21: 0 errors, WNS=8.341ns, bitstream generated and flashed to SRAM).
On a machine with Vivado 2024.2 and the board connected:
```
cd /Users/preaw/Documents/Preaw_Project-NT && ./vivado.sh -mode batch -source "Road to A (vivado game)/scripts/build.tcl"
# check "Road to A (vivado game)/sim/timing.rpt": WNS must be >= 0
/opt/homebrew/bin/openFPGALoader -b nexys_a7_100 "Road to A (vivado game)/build/top.bit"
```
`build.tcl` reads all `rtl/*.v`, uses `-top top -part xc7a100tcsg324-1`, writes `build/top.bit`.

## Demo switch cheat sheet
- SW[15] = reset (FSM → INIT).
- SW[14:12] = start grade: 000 F, 001 D, 010 C, 011 B, 100 A.
- SW[1:0] = tray slot: 00/01/10, 11 = none.
- SW[3:0] = quiz answer (only during quiz).
- BTNU/D/L/R = move cursor; BTNC = place / submit quiz / restart after end screen.

## Outputs
- VGA: board, green/red ghost, ice (light blue), bomb (red), 3-slot tray, journey bar, status panel, quiz/win/game-over screens.
- 7-seg: digits 7-6 move timer, digit 5 grade letter (F,d,C,b,A), digit 4 bomb count (blank if none), digits 3-0 score.
- LED[4:0] grade progress, LED[13] ice, LED[14] bomb, LED[15] GAME_OVER (on) / WIN (blink).

## NOT VERIFIED
- On-board visual/gameplay behaviour (bitstream loaded, not yet visually checked).
- SRAM flash is volatile; reflash after power cycle.
- clk_gen is a behavioural /4 divider stand-in; replace with the LAB10 MMCM version if the lab build requires it (see DECISIONS.md).
- Stretch goals (rotate90, LD16 warning, PWM audio) not implemented.
