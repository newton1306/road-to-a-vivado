# DECISIONS.md

Decisions are logged so a fresh agent continues identically. Format: date, question, DECIDED, reason.

## 2026-11-21 — spec Section 16 resolutions (resolved NOW, defaults)
- Q: Ice at grade C (hazard table vs grade table)? DECIDED: hazard rules table wins → ice at D, B, A only (not C). Reason: Section 16 item 1 explicitly says implement per hazard table.
- Q: Ice at grade A? DECIDED: yes (inherited from B). Reason: Section 16 item 2.
- Q: Quiz demotion at lowest bomb grade? DECIDED: demote one grade, never below F (C→D→...→F; at F no further demotion). Reason: Section 16 item 3.
- Q: Move timer at F? DECIDED: none; starts at D (and above). Reason: Section 16 item 4 + hazard table.
- Q: SW[1:0]=11 with BTNC? DECIDED: no block selected; BTNC does nothing (no state change). Reason: Section 16 item 6.
- Q: Move timer timeout floor? DECIDED: −20 but never below current grade's start score. Reason: Section 2.3.
- Q: Score on demotion? DECIDED: reset to demoted grade's start score (F0 D150 C400 B750 A1200). Reason: Section 16 item 7.
- Q: Score saturation? DECIDED: 9999 (14-bit score register). Reason: Section 2.3.
- Q: Hazard-rules table vs grade table priority generally? DECIDED: hazard-rules table (Section 9) beats grade table (Section 2.1). Reason: Section 16 item 1 precedent.

## 2026-11-21 — encodings not fixed by spec (Section 16 item 5)
- Grade code (3-bit): 000=F,001=D,010=C,011=B,100=A. WIN is a game_ctrl state, not a grade code.
- Op code (2-bit): 00=AND, 01=OR, 10=XOR, 11=ADD (4-bit ADD, low 4 bits compared).
- Shape index: 4-bit 0..15. Shape 0=2x2 square, 1=1x4 horizontal, 2=4x1 vertical, 3=L, 4=J, 5=T, 6=3x3 square, 7=1x3, 8=3x1, 9=1x1, 10=1x2, 11=2x1, 12=S, 13=Z, 14=plus, 15=2x3 rectangle. Includes required square/bar/L (Section 16 item 5).
- 3-bit colour palette: 000=empty/black, 001=green(fit ghost), 010=red(no-fit ghost/bomb), 011=light blue(ice), 100=orange, 101=magenta/pink, 110=dark blue, 111=yellow/gold.
- Board cell bit order: index = row*8 + col (row 0 top). Row r = bits [r*8 +: 8], col c = bits {c, c+8, ..., c+56}.
- Tray slot x positions: slot0 x=160, slot1 x=272, slot2 x=384, each 96px wide, 16px gaps, centered at 320 (Section 4.1 suggestion).
- Screen text font: 8x16; generated 5x7 glyphs placed in rows 2..8 of each 8x16 cell (compact, spec says "font 8x16" geometry).

## 2026-11-21 — clocking
- clk_gen.v from LAB10 is NOT present in repo. DECIDED: provide our own synthesizable clk_gen behavioural stand-in (25 MHz /4 counter from 100 MHz, locked=1) guarded by `ifdef SYNTHESIS for an MMCM swap later. Logged as [YOU]: replace with lab MMCM version if required for the board build. Reason: spec says reuse but file absent; keep top synthesizable FLASH-FIRST.
- Simulation uses TICK_CYCLES=10 (tick_gen) and DEBOUNCE_CYCLES small via parameter override.

## 2026-11-21 — start-grade demo
- level_ctrl only promotes by score when game_ctrl asserts chk_en (in LEVEL state). On INIT grade = SW[14:12] and score = floor_of(start_grade) (NOT 0). Reason: with score 0 the first LEVEL check would demote a demo-started grade back to F; loading the start grade's floor keeps the demo grade stable. Slight deviation from 'clear score', necessary for the demo switch to work.

## 2026-11-21 — tooling
- iverilog/vvp not installed by brew; built from source (steveicarus/iverilog) with brew bison/flex in PATH, prefix $HOME/.local/iverilog. scripts/run_tests.sh uses that absolute path. Verified iverilog 14.0 compiles+runs a smoke test THIS session.
- vivado NOT on PATH; builds/board flashing NOT VERIFIED here. Milestones still tagged; [FLASH] gives commands.

## 2026-11-21 — Vivado synthesis fixes (verified THIS session)
- Q: Synthesis failed in bomb_ctrl? DECIDED: replaced loop-variable early-exit (`k = 64`) with a `found` flag; Vivado now converges. Reason: Synth 8-3380 loop condition does not converge.
- Q: DRC multiple-driver on move_zero/ice_zero? DECIDED: removed continuous assignments in top and use sec_timer `.zero` outputs directly. Reason: MDRV-1.
- Q: Vivado availability? DECIDED: use /Users/preaw/Documents/Preaw_Project-NT/vivado.sh (Docker vivado-base:2024.2, workspace mounted at /workspace). Reason: vivado not on PATH.
- Build result: 0 errors, 0 critical warnings, WNS=8.341ns, build/top.bit generated. Flash: openFPGALoader -b nexys_a7_100 build/top.bit -> Load SRAM 100%, done 1 (SRAM volatile).
