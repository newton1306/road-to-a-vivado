# docs/CONTROLS.md — CURRENT build controls & how to play (source of truth)

## Physical controls
- CPU_RESETN (red CPU RESET button): full hardware reset (`rst_n = CPU_RESETN & ~SW[15]`, 3-FF synchronized on 25 MHz `clk`). VGA pixel clock (`MMCME2_BASE`) stays locked so the monitor never drops sync during reset.
- SW[15]: reset game to the START screen (active high).
- SW[14:12]: start grade latched when starting from START screen: 000=F, 001=D, 010=C, 011=B, 100=A (values >100 clamp to A).
- SW[11]: mute PWM audio SFX (0 = sound ON, 1 = muted).
- SW[1:0]: select tray block: 00=slot0, 01=slot1, 10=slot2, 11=none (BTNC places nothing). Used slots show "USED" and cannot be placed again.
- BTNU / BTND / BTNL / BTNR: move the ghost cursor one cell per press (10 ms debounced, 1 pulse per press).
- BTNC: START -> begin play; PLAY -> place selected block when ghost is green; QUIZ -> submit SW[3:0] answer; GAME OVER/WIN -> back to START.
- SW[3:0]: 4-bit quiz answer (only while the quiz modal is open; live visual switches shown on screen).

## Outputs
- VGA 640x480@60: Deep navy Block Blast arcade UI with 3D beveled tiles, centered tray shapes, pixel-art Professor/Bomb/Trophy/Ice/Blast sprites, journey progress bar, move/ice/rotation bars, visual quiz switches, and Professor WIN screen.
- 7-seg (active low, AN[7] leftmost -> AN[0] rightmost): digits 7-6 move timer (`--` in F), digit 5 grade letter (F,d,C,b,A), digit 4 bomb countdown (blank if inactive), digits 3-0 score.
- LED[4:0]: grade progress (F->A). LED[7:5]: unused tray slots. LED[12:8]: live button press indicators. LED[13]: ice on board. LED[14]: bomb active. LED[15]: on=GAME OVER, blinking=WIN.
- RGB LED LD16 (`LED16_R`): blinks red when bomb has <= 2 moves left.
- Audio jack (`AUD_PWM`, `AUD_SD`): short PWM sound effects for move, place, line clear, bomb defuse, explosion, quiz, promotion, win, and game over.

## Rules
1. Press BTNC on START to play. Place 1 of 3 blocks (+1/cell). Full rows/cols (without ice) clear for `+10*n^2`. Reach 2000 points to WIN.
2. GAME OVER when no unused block fits anywhere. Press BTNC -> START -> BTNC to play again (fresh board, grade relatched from SW[14:12]).
3. Grade D/B/A: 20 s move timer (timeout -20, floor = grade start); Ice every 5 moves if none on board (3 cells freeze 40 s, block line clear; melting re-runs line clear).
4. Grade C/B/A: bomb with 8-move countdown; clear its line to defuse (+50); at 0 it explodes (row+column cleared) and opens a 15 s logic quiz.
5. Quiz: set SW[3:0]=answer (AND/OR/XOR/4-bit ADD), press BTNC within 15 s; correct +30, wrong/timeout drops one grade (never below F) and resets score to that grade's floor.
6. Grade A stretch goal: every 40 s (3 s warning border flash + status alert), board, ice, and bomb rotate 90 deg clockwise.
