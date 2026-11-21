# docs/CONTROLS.md — CURRENT build controls & how to play (source of truth)

## Physical controls
- **USB Mouse (PRIMARY, via onboard USB-HID Host / PIC24 on `PS2_CLK` F4 + `PS2_DATA` B2)**:
  - **Boot HID mouse** (wired USB optical mouse recommended; wireless works only if receiver natively supports Boot HID protocol).
  - **START / GAME OVER / WIN**: Left-click anywhere (or click `CLICK OR BTNC TO PLAY!`) to start / continue.
  - **PLAY**: Click & hold a block in **SLOT 0 / 1 / 2**, drag directly onto the **8x8 grid** (snaps cleanly to a green fit / red conflict ghost preview), and release left button to place. Left-clicking an empty cell with a slot already selected also places; right-click cancels drag or cycles to the next unused tray slot.
  - **QUIZ**: Left-click the 4 visual switch icons (`SW3..SW0`) to toggle answer bits, then click **`CLICK / BTNC TO SUBMIT`** (or right-click).
- **CPU_RESETN (red CPU RESET button, pin C12)**: only hardware reset (`rst_n = CPU_RESETN & locked`, 3-FF synchronized on 25 MHz `clk`). VGA pixel clock (`MMCME2_BASE`) stays locked so the monitor never drops sync during reset. `SW[15]` no longer resets.
- **SW[15:11] (Demo Cheat Stage Jump Switches)**:
  - `SW[15]` = Grade F (0), `SW[14]` = Grade D (150), `SW[13]` = Grade C (400), `SW[12]` = Grade B (750), `SW[11]` = Grade A (1200).
  - On START screen: selects starting grade. During PLAY / QUIZ / GAME OVER / WIN: flipping any switch `SW[15:11]` UP jumps immediately to that stage cleanly.
- **SW[10]**: mute PWM audio SFX (0 = sound ON, 1 = muted).
- **Backup Physical Controls**: `SW[1:0]` selects tray slot (`00=slot0, 01=slot1, 10=slot2, 11=none`, synced live when flipped), `BTNU/D/L/R` moves cursor, `BTNC` places / submits / confirms, `SW[3:0]` sets 4-bit quiz answer (XOR-combined with clicked visual switches).

## Outputs
- VGA 640x480@60: Deep navy Block Blast arcade UI with 3D beveled tiles, floating full-size dragged block + crisp arrow cursor, centered tray shapes, pixel-art Professor/Bomb/Trophy/Ice/Blast sprites, journey progress bar, move/ice/rotation bars, visual quiz switches + submit button, and Professor WIN screen.
- 7-seg (active low, AN[7] leftmost -> AN[0] rightmost): digits 7-6 move timer (`--` in F), digit 5 grade letter (F,d,C,b,A), digit 4 bomb countdown (blank if inactive), digits 3-0 score.
- LED[4:0]: grade progress (F->A). LED[7:5]: unused tray slots. LED[12:8]: live button press indicators. LED[13]: ice on board. LED[14]: bomb active. LED[15]: on=GAME OVER, blinking=WIN.
- RGB LED LD16 (`LED16_R`): blinks red when bomb has <= 2 moves left.
- Audio jack (`AUD_PWM`, `AUD_SD`): short PWM sound effects for move, place, line clear, bomb defuse, explosion, quiz, promotion, win, and game over.

## Rules
1. Click screen (or press BTNC) on START to play. Drag 1 of 3 blocks from the tray onto the 8x8 board (+1/cell). Full rows/cols (without ice) clear for `+10*n^2`. Reach 2000 points to WIN.
2. GAME OVER when no unused block fits anywhere. Click / press BTNC -> START -> Play again (or flip any `SW[15:11]` to demo jump immediately).
3. Grade D/B/A: 20 s move timer (timeout -20, floor = grade start); Ice every 5 moves if none on board (3 cells freeze 40 s, block line clear; melting re-runs line clear).
4. Grade C/B/A: bomb with 8-move countdown; clear its line to defuse (+50); at 0 it explodes (row+column cleared) and opens a 15 s logic quiz.
5. Quiz: click visual switches (or set `SW[3:0]`) to the 4-bit answer (AND/OR/XOR/4-bit ADD) and click SUBMIT (or press BTNC) within 15 s; correct +30, wrong/timeout drops one grade (never below F) and resets score to that grade's floor.
6. Grade A stretch goal: every 40 s (3 s warning border flash + status alert), board, ice, and bomb rotate 90 deg clockwise.
