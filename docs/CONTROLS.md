# docs/CONTROLS.md — CURRENT build controls & how to play (source of truth)

## Build status
- 24/24 testbenches PASS (verified 2026-11-21).
- Vivado build VERIFIED 2026-11-21: 0 errors, 0 critical warnings, WNS=8.316ns; build/top.bit flashed to SRAM (Load 100%, done 1). On-monitor look NOT VERIFIED by the agent; offscreen PNGs of all 5 screens were inspected.

## Physical controls
- CPU_RESETN (red CPU RESET button): full hardware reset. Sync `rst_n = CPU_RESETN & ~SW[15]`; release -> START screen. Safe in any state.
- SW[15]: reset game to the START screen (active high, same effect as the reset button).
- SW[14:12]: start grade, latched when the game starts: 000=F, 001=D, 010=C, 011=B, 100=A. Score starts at that grade's floor so the demo grade sticks.
- SW[1:0]: select tray block: 00=slot0, 01=slot1, 10=slot2, 11=none (BTNC places nothing). A placed slot turns gray and cannot be placed again; flip SW[1:0] to an unused slot. "(SEL)" shows only for a usable selected slot.
- BTNU / BTND / BTNL / BTNR: move the ghost cursor one cell per press.
- BTNC: START screen -> begin play; place block (when ghost is green); submit quiz answer; GAME OVER/WIN -> back to START (press again to play).
- SW[3:0]: 4-bit quiz answer (only while the quiz panel is open).

## Outputs
- VGA 640x480@60: START screen (title, instructions, grade path), 8x8 board with bevel blocks, cursor/ghost, ice, bomb, status panel (GRADE/NEXT/MOVE/BOMB/ICE), legend, 3 tray slots (SLOT 0/1/2), quiz panel (big binary question, answer/timer), GAME OVER and WIN panels.
- 7-seg (active low): digits 7-6 move timer, digit 5 grade letter (F,d,C,b,A), digit 4 bomb countdown (blank if inactive), digits 3-0 score.
- LED[4:0]: grade progress (one more LED per grade F->A). LED[13]: ice present. LED[14]: bomb active. LED[15]: on=GAME OVER, blinking=WIN.

## Rules (5 lines)
1. Press BTNC on START to play. Place one of 3 blocks; +1/cell. Full rows/columns (without ice) clear for +10*n^2. Reach 2000 points to WIN.
2. GAME OVER when no unused block fits anywhere. GAME OVER/WIN -> BTNC -> START -> BTNC -> new game (fresh board, grade relatched from SW[14:12]).
3. Grade D (and above): 20 s move timer (timeout -20, floor = grade start); ice every 5 moves if none (3 cells freeze 40 s; ice blocks its line's clear; ice at D/B/A only).
4. Grade C (and above): bomb with 8-move countdown; clear its line to defuse (+50); at 0 it explodes (row+column cleared) and opens a logic quiz (C/B: 3 moves after last bomb, A: immediately).
5. Quiz: set SW[3:0]=answer (AND/OR/XOR/4-bit ADD), press BTNC within 15 s; correct +30, wrong/timeout drops one grade (never below F) and resets score to that grade's floor.
