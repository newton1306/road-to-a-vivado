# docs/CONTROLS.md — CURRENT build controls & how to play (source of truth)

## Build status
- Promised features implemented and simulated (23/23 testbenches PASS, verified 2026-11-21).
- Vivado build VERIFIED 2026-11-21: 0 errors, WNS=8.341ns, bitstream flashed to SRAM. On-board behaviour not yet visually checked.

## Physical controls
- SW[15]: reset game (FSM → INIT from any state).
- SW[14:12]: start grade after reset: 000=F, 001=D, 010=C, 011=B, 100=A. (Score starts at that grade's start score so the demo grade sticks.)
- SW[1:0]: select tray block: 00=slot0, 01=slot1, 10=slot2, 11=none (BTNC does nothing).
- BTNU / BTND / BTNL / BTNR: move the green ghost cursor one cell per press.
- BTNC: place block (when ghost green); submit quiz answer (during quiz); start new game after GAME OVER / WIN.
- SW[3:0]: 4-bit quiz answer (only while quiz screen open).

## Outputs
- VGA 640x480@60: 8x8 board, green/red ghost, light-blue ice, red bomb, 3 tray slots (x=160/272/384), journey bar, status panel, quiz/win/game-over screens.
- 7-seg (active low): digits 7-6 move timer, digit 5 grade letter (F,d,C,b,A), digit 4 bomb countdown (blank if inactive), digits 3-0 score.
- LED[4:0]: grade progress (one more LED per grade F→A). LED[13]: ice present. LED[14]: bomb active. LED[15]: on=GAME OVER, blinking=WIN.

## Rules (5 lines)
1. Place one of 3 blocks; +1/cell. Full rows/columns (without ice) clear for +10×n². Reach 2000 points to WIN.
2. GAME OVER when no unused block fits anywhere; BTNC restarts.
3. Grade D (and above): 20 s move timer (timeout −20, floor = grade start); ice every 5 moves if none (3 cells freeze 40 s, ice blocks its line's clear; ice at D/B/A only).
4. Grade C (and above): bomb with 8-move countdown; clear its line to defuse (+50); at 0 it explodes (row+column cleared) and opens a logic quiz (C/B: 3 moves after last bomb, A: immediately).
5. Quiz: set SW[3:0]=answer (AND/OR/XOR/4-bit ADD), press BTNC within 15 s; correct +30, wrong/timeout drops one grade (never below F) and resets score to that grade's start score.
