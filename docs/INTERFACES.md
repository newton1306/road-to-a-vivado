# docs/INTERFACES.md — FROZEN module interfaces & shared encodings

Verilog-2001, single 25 MHz `clk`, synchronous active-low `rst_n` unless noted.
Board cell index = `row*8 + col` (row0 top). Vector bit `i` = cell i.
Frozen after Phase 0; changes only via interface-change procedure (edit here first, then users/tbs, run suite, log DECISIONS.md).

## Shared encodings
- **grade[2:0]**: 000=F, 001=D, 010=C, 011=B, 100=A. (WIN is a game_ctrl state, not a grade code.)
- **grade start score**: F=0, D=150, C=400, B=750, A=1200. Score 14-bit, saturates 9999.
- **op[1:0]**: 00=AND, 01=OR, 10=XOR, 11=ADD (4-bit add, low nibble compared).
- **shape idx[3:0]**: 0=2x2 square, 1=1x4 horiz, 2=4x1 vert, 3=L, 4=J, 5=T, 6=3x3, 7=1x3, 8=3x1, 9=1x1, 10=1x2, 11=2x1, 12=S, 13=Z, 14=plus, 15=2x3.
- **colour[2:0]**: 000=empty/black, 001=green(fit), 010=red(nofit/bomb), 011=lightblue(ice), 100=orange, 101=magenta, 110=darkblue, 111=yellow.
- **screen[3:0]** (game_ctrl state code): 0=INIT,1=PLAY,2=PLACE,3=CLEAR,4=BOMB,5=EXPLODE,6=QUIZ,7=HAZARD,8=LEVEL,9=REFILL,10=CHECK,11=TIMEOUT,12=MELT,13=START,14=GAME_OVER,15=WIN. (13 was ROTATE; ROTATE was never implemented and is reused as the START screen.)
- **FSM codes above are the canonical state encodings.** Video/7-seg only READ.

## clk_gen
- in: `clk_in`, `rst_n`
- out: `clk_out` (25 MHz from 100 MHz /4), `locked` (1 when stable)

## tick_gen #(TICK_CYCLES=25000000)
- in: `clk`, `rst_n`
- out: `tick` (1 clk pulse every TICK_CYCLES clocks)

## input_conditioner #(DEBOUNCE_CYCLES=250000)
- in: `clk`, `rst_n`, `btn_u`, `btn_d`, `btn_l`, `btn_r`, `btn_c` (raw, active-high)
- out: `pulse_u`, `pulse_d`, `pulse_l`, `pulse_r`, `pulse_c` (1 clk pulse per press)

## sec_timer #(START=20)
- in: `clk`, `rst_n`, `load` (sync load START), `en` (count enable), `tick` (1 s pulse)
- out: `zero` (=1 when value==0), `value[7:0]`

## lfsr16
- in: `clk`, `rst_n`, `advance` (shift when 1), `seed[15:0]` (loaded on rst release / when seed_en)
- out: `q[15:0]` (taps 16,15,13,4 → 0-index 15,14,12,3)

## shape_rom (combinational)
- in: `idx[3:0]`
- out: `mask[24:0]` (5x5, bit = row*5+col), `color[2:0]`

## board_reg
- in: `clk`, `rst_n`
- in: `place_en`, `place_mask[63:0]`, `place_color[2:0]`
- in: `clear_en`, `clear_mask[63:0]`
- in: `melt_en`, `ice_set_en`, `ice_mask[63:0]`
- in: `explode_en`, `explode_row[2:0]`, `explode_col[2:0]`
- in: `rotate_en`
- out: `occupied[63:0]`, `color[191:0]` (cell i = color[i*3 +: 3]), `ice[63:0]`
- priority (same cycle): rst > place > clear > explode > rotate > melt > ice_set

## placement_check (combinational)
- in: `shape_mask[24:0]`, `cursor_col[2:0]`, `cursor_row[2:0]`, `occupied[63:0]`
- out: `placed_mask[63:0]` (in-bounds set bits shifted to board), `fits` (1 iff all set bits in-bounds AND (placed_mask & occupied)==0)

## line_clear (combinational)
- in: `occupied[63:0]`, `ice[63:0]`
- out: `clear_mask[63:0]` (union of cells in full, ice-free rows/cols), `n[4:0]` (number of such lines, 0..16)

## score_unit
- in: `clk`, `rst_n`, `floor[13:0]` (grade start score = lower bound)
- in: `load_en`, `load_val[13:0]`, `add_en`, `add_amt[13:0]`, `sub_en`, `sub_amt[13:0]`
- out: `score[13:0]`
- priority: rst > load > add (>min 9999) > sub (>max floor)

## level_ctrl
- in: `clk`, `rst_n`, `start_load` (load `start_grade` and its floor; asserted in START), `chk_en` (promotion check enable), `demote_en`, `start_grade[2:0]`, `score[13:0]`
- out: `grade[2:0]`, `floor[13:0]`, `move_en` (grade>=D), `ice_en` (grade D/B/A), `bomb_en` (grade>=C)
- priority: rst > start_load > demote > chk. on demote: grade = max(grade-1, F); chk_en promotes by absolute thresholds 150/400/750/1200

## freeze_ctrl (combinational selection)
- in: `clk`, `rst_n`, `trigger`, `occupied[63:0]`, `rand[15:0]`
- out: `ice_mask[63:0]` (3 occupied cells picked via bounded 64-step scan from rand[5:0]), `valid` (1 if 3 found)

## bomb_ctrl
- in: `clk`, `rst_n`, `trigger` (spawn), `finish` (deactivate after explode/defuse), `occupied[63:0]`, `rand[15:0]`, `move_pulse` (decrement each placement), `clear_mask[63:0]`, `clear_valid`
- out: `active`, `pos[5:0]`, `count[3:0]` (8 down to 0), `defused` (combinational), `exploded` (combinational)
- spawn: random empty cell (bounded 64-step scan); defuse = active && clear_mask[pos] && clear_valid

## quiz_gen #(QUIZ_SEC=15)
- in: `clk`, `rst_n`, `start` (latch question, load timer, active<=1), `submit`, `tick`, `rand[15:0]`, `ans[3:0]` (SW[3:0])
- out: `active`, `a[3:0]`, `b[3:0]`, `op[1:0]`, `result[3:0]`, `time_left[6:0]`, `correct` (pulse), `wrong` (pulse), `timeout` (pulse)
- on submit: correct if ans==result else wrong; on timer==0: timeout pulse, active<=0

## vga_sync (LAB10-compatible)
- in: `clk` (25 MHz), `rst_n`
- out: `hs`, `vs` (active low), `video_on`, `x[9:0]`, `y[9:0]`
- timing: H 640+16+96+48=800, V 480+10+2+33=525

## font_rom (combinational)
- in: `ch[7:0]` (ASCII), `row[3:0]` (0..15)
- out: `bits[7:0]` (1 = lit; MSB = leftmost)

## text_layer (combinational)
- in: `screen[3:0]`, `cc[6:0]` (char col 0..79), `cr[4:0]` (char row 0..29), `score[13:0]`, `grade[2:0]`, `move_time[5:0]`, `bomb_count[3:0]`, `ice_time[5:0]`, `qa[3:0]`, `qb[3:0]`, `qop[1:0]`, `qans[3:0]`, `quiz_time[6:0]`, `final_grade[2:0]`, `sel_sw[1:0]`, `slot_used[2:0]`
- out: `ch[7:0]` (ASCII, 0x20 space default)
- play layout shown for every state except START(13), QUIZ(6), GAME_OVER(14), WIN(15)
- START(13) shows the title/instructions panel; QUIZ(6) shows the quiz prompt

## head_text (combinational, generated)
- in: `screen[3:0]`, `bc[5:0]` (big char col 0..39), `br[3:0]` (big char row 0..14), `score[13:0]`, `qop[1:0]`, `qa[3:0]`, `qb[3:0]`
- out: `ch[7:0]` (ASCII, 0x20 space default)
- grid 40x15 cells of 16x32 px (2x the 8x16 font). Generated by scripts/gen_head_text.py -> rtl/head_text.v.
- rows: PLAY score br0; START title br4; QUIZ headline br4 + question br6; GAME_OVER/WIN title br5.

## renderer
- in: `clk`, `rst_n`, `x[9:0]`, `y[9:0]`, `video_on`, `screen[3:0]`
- in: `occupied[63:0]`, `color[191:0]`, `ice[63:0]`, `ghost_mask[63:0]`, `ghost_fits`
- in: `bomb_active`, `bomb_pos[5:0]`, `bomb_count[3:0]`
- in: `sel_sw[1:0]`, `slot_used[2:0]`, `cursor_col[2:0]`, `cursor_row[2:0]`
- in: `tray_mask0/1/2[24:0]`, `tray_color0/1/2[2:0]`
- in: `score[13:0]`, `grade[2:0]`, `move_time[5:0]`, `bomb_count[3:0]`, `ice_time[5:0]`
- in: `qa[3:0]`, `qb[3:0]`, `qop[1:0]`, `qans[3:0]`, `quiz_time[6:0]`, `final_grade[2:0]`
- out: `vga_r[3:0]`, `vga_g[3:0]`, `vga_b[3:0]`, `hs`, `vs` (registered)
- instantiates `text_layer` (8x16 small text) and `head_text` (16x32 big text); big text overlay origin y=12

## bin2bcd (combinational, double dabble)
- in: `bin[13:0]`
- out: `th[3:0]`, `hu[3:0]`, `te[3:0]`, `on[3:0]`

## seg7_driver
- in: `clk`, `rst_n`, `score[13:0]`, `grade[2:0]`, `move_time[5:0]`, `bomb_count[3:0]`, `bomb_active`
- out: `an[7:0]` (active low), `seg[6:0]` = {CA,CB,CC,CD,CE,CF,CG} (active low)
- digits: 7-6 move timer (tens,ones), 5 grade letter (F,d,C,b,A), 4 bomb count (blank if inactive), 3-0 score

## game_ctrl (main FSM — only writer of game state)
- in: `clk`, `rst_n`, `tick`, `pulse_u/pulse_d/pulse_l/pulse_r/pulse_c`, `sel_sw[1:0]`, `ans_sw[3:0]`, `start_grade[2:0]`
- in: `ghost_mask[63:0]`, `ghost_fits`, `clear_mask[63:0]`, `n_clear[4:0]`, `occupied[63:0]`, `ice[63:0]`
- in: `freeze_mask[63:0]`, `freeze_valid`, `bomb_active`, `bomb_defused`, `bomb_exploded`
- in: `quiz_correct`, `quiz_wrong`, `quiz_timeout`, `move_zero`, `ice_zero`
- in: `score[13:0]`, `grade[2:0]`, `rand[15:0]`
- out: `state[3:0]`, `cursor_col[2:0]`, `cursor_row[2:0]`, `slot_used[2:0]`, `sel_idx[1:0]`, `start_load` (asserted in START; relatches start grade)
- out: `place_en`, `place_color[2:0]`, `clear_en`, `clear_mask[63:0]` (all-ones in INIT), `melt_en`, `ice_set_en`, `explode_en`
- out: `score_load_en`, `score_load_val[13:0]`, `score_add_en`, `score_add_amt[13:0]`, `score_sub_en`, `score_sub_amt[13:0]`
- out: `lvl_chk_en`, `lvl_demote_en`
- out: `freeze_trigger`, `bomb_trigger`, `bomb_finish`, `bomb_move_pulse`, `quiz_start`, `lfsr_advance`
- out: `check_col[2:0]`, `check_row[2:0]`, `check_slot[1:0]` (scan coordinates for CHECK state)
- out: `move_load`, `move_en`, `ice_load`, `ice_en`
- out: `tray0[3:0]`, `tray1[3:0]`, `tray2[3:0]`, `final_grade[2:0]`
- reset: rst_n -> START(13); START + pulse_c -> INIT(0); GAME_OVER(14)/WIN(15) + pulse_c -> START(13). INIT lasts 2 cycles (internal `init_done`) so the registered all-ones `clear_mask` is visible to board_reg for one full clear cycle.

## top
- in: `CLK100MHZ`, `CPU_RESETN` (active-low reset button, pin C12), `BTNU/BTND/BTNL/BTNR/BTNC`, `SW[15:0]`
- out: `VGA_R/G/B[3:0]`, `VGA_HS`, `VGA_VS`, `AN[7:0]`, `CA..CG`, `LED[15:0]`
- internal reset: `rst_n = CPU_RESETN & ~SW[15]` (button and switch both reset; switch15 high = reset)
- (stretch omitted until M6)
