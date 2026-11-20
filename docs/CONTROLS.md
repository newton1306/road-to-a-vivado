# docs/CONTROLS.md — CURRENT build controls & how to play (source of truth)

Update whenever behaviour changes; announce only the delta in chat with [CONTROL]/[HOWTO].

## Build status
- M0 bring-up only (board SYNTHESIS/flash NOT VERIFIED — Vivado not available here).

## Physical controls (per spec, no deviations yet)
- SW[15]: reset game (FSM → INIT from any state).
- SW[14:12]: start grade after reset: 000=F, 001=D, 010=C, 011=B, 100=A.
- SW[1:0]: select tray block: 00=slot0, 01=slot1, 10=slot2, 11=none.
- BTNU / BTND / BTNL / BTNR: move cursor one cell per press.
- BTNC: place block (when ghost is green); submit quiz answer (during quiz); start new game after GAME OVER / WIN.
- SW[3:0]: 4-bit quiz answer (only while quiz screen open).

## Outputs
- VGA 640x480@60: board 8x8, ghost (green fits / red no-fit), tray 3 slots at x=160/272/384, status panel, journey bar.
- 7-seg digits 7-6: move timer; digit 5: grade letter (F,d,C,b,A); digit 4: bomb countdown (blank if none); digits 3-0: score.
- LED[4:0]: grade progress (one more LED per grade F→A). LED[13]: ice on board. LED[14]: bomb active. LED[15]: on=GAME OVER, blinking=WIN.

## Rules (5 lines)
1. Place one of 3 blocks; +1 per cell. Full rows/columns clear for +10×n²; aim for 2000 points to WIN.
2. Game ends (GAME OVER) when no unused block fits anywhere; BTNC restarts.
3. Grade D adds a 20 s move timer (timeout −20, floor = grade start score) and ice (every 5 moves if none; 3 cells freeze 40 s; ice blocks its line's clear).
4. Grade C adds a bomb (8-move countdown; clear its line to defuse +50; at 0 it explodes, clears its row+column, opens a logic quiz).
5. Quiz: set SW[3:0] = answer, BTNC submits within 15 s; correct +30, wrong/timeout drops one grade (never below F) and score resets to that grade's start score. Ice not at C; move timer not at F.
