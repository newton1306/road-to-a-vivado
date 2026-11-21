module top (
    input  wire CLK100MHZ,
    input  wire CPU_RESETN,
    input  wire BTNU,
    input  wire BTND,
    input  wire BTNL,
    input  wire BTNR,
    input  wire BTNC,
    input  wire [15:0] SW,
    output wire [3:0] VGA_R,
    output wire [3:0] VGA_G,
    output wire [3:0] VGA_B,
    output wire VGA_HS,
    output wire VGA_VS,
    output wire [7:0] AN,
    output wire CA, CB, CC, CD, CE, CF, CG, DP,
    output wire [15:0] LED
);
    wire clk;
    wire locked;
    wire rst_n = CPU_RESETN & ~SW[15];
    wire [3:0] gc_state;
    wire [2:0] gc_cursor_col, gc_cursor_row, gc_check_col, gc_check_row, gc_final_grade;
    wire [1:0] gc_sel_idx, gc_check_slot;
    wire [2:0] gc_slot_used, gc_place_color;
    wire gc_place_en, gc_clear_en, gc_melt_en, gc_ice_set_en, gc_explode_en;
    wire [63:0] gc_clear_mask_out;
    wire gc_score_load_en, gc_score_add_en, gc_score_sub_en, gc_lvl_chk_en, gc_lvl_demote_en;
    wire [13:0] gc_score_load_val, gc_score_add_amt, gc_score_sub_amt;
    wire gc_freeze_trigger, gc_bomb_trigger, gc_bomb_finish, gc_bomb_move_pulse, gc_quiz_start, gc_lfsr_advance;
    wire gc_move_load, gc_move_en, gc_ice_load, gc_ice_en, gc_start_load;
    wire [3:0] gc_tray0, gc_tray1, gc_tray2;

    wire [4:0] pulse;
    wire tick;
    wire hs, vs, video_on;
    wire [9:0] vx, vy;
    wire [15:0] rnd;
    wire [13:0] score;
    wire [2:0] grade;
    wire [13:0] floor_score;
    wire move_en_lvl, ice_en_lvl, bomb_en_lvl;
    wire [7:0] move_val, ice_val;
    wire [63:0] occupied, ice, color_occ_unused;
    wire [191:0] cell_color;
    wire [63:0] line_mask;
    wire [4:0] n_clear;
    wire [24:0] tray_mask0, tray_mask1, tray_mask2;
    wire [2:0] tray_col0, tray_col1, tray_col2;
    wire [24:0] pc_mask;
    wire [63:0] ghost_mask;
    wire ghost_fits;
    wire [63:0] freeze_mask;
    wire freeze_valid;
    wire bomb_active, bomb_defused, bomb_exploded;
    wire [5:0] bomb_pos;
    wire [3:0] bomb_count;
    wire quiz_active, quiz_correct, quiz_wrong, quiz_timeout;
    wire [3:0] qa, qb, qresult;
    wire [1:0] qop;
    wire [6:0] quiz_time;
    wire seg_ca, seg_cb, seg_cc, seg_cd, seg_ce, seg_cf, seg_cg, seg_dp;

    clk_gen u_clk(.clk_in(CLK100MHZ), .rst_n(rst_n), .clk_out(clk), .locked(locked));

    input_conditioner #(.DEBOUNCE_CYCLES(250000)) u_in (
        .clk(clk), .rst_n(rst_n),
        .btn({BTNC, BTNR, BTND, BTNL, BTNU}),
        .pulse(pulse)
    );
    tick_gen #(.TICK_CYCLES(25000000)) u_tick(.clk(clk), .rst_n(rst_n), .tick(tick));

    vga_sync u_vga(.clk(clk), .rst_n(rst_n), .hs(hs), .vs(vs), .video_on(video_on), .x(vx), .y(vy));

    lfsr16 u_lfsr(.clk(clk), .rst_n(rst_n), .advance(gc_lfsr_advance), .seed(16'd0), .q(rnd));

    level_ctrl u_level(
        .clk(clk), .rst_n(rst_n), .chk_en(gc_lvl_chk_en), .demote_en(gc_lvl_demote_en),
        .start_load(gc_start_load), .start_grade(SW[14:12]), .score(score),
        .grade(grade), .floor(floor_score), .move_en(move_en_lvl), .ice_en(ice_en_lvl), .bomb_en(bomb_en_lvl)
    );

    score_unit u_score(
        .clk(clk), .rst_n(rst_n), .floor(floor_score),
        .load_en(gc_score_load_en), .load_val(gc_score_load_val),
        .add_en(gc_score_add_en), .add_amt(gc_score_add_amt),
        .sub_en(gc_score_sub_en), .sub_amt(gc_score_sub_amt),
        .score(score)
    );

    wire move_zero;
    wire ice_zero;
    sec_timer #(.START(20)) u_movetimer(
        .clk(clk), .rst_n(rst_n), .load(gc_move_load), .en(gc_move_en), .tick(tick),
        .zero(move_zero), .value(move_val)
    );
    sec_timer #(.START(40)) u_icetimer(
        .clk(clk), .rst_n(rst_n), .load(gc_ice_load), .en(gc_ice_en), .tick(tick),
        .zero(ice_zero), .value(ice_val)
    );

    line_clear u_lc(.occupied(occupied), .ice(ice), .clear_mask(line_mask), .n(n_clear));

    wire [63:0] board_clear_mask = (gc_state == 4'd0) ? gc_clear_mask_out : line_mask;
    board_reg u_board(
        .clk(clk), .rst_n(rst_n),
        .place_en(gc_place_en), .place_mask(ghost_mask), .place_color(gc_place_color),
        .clear_en(gc_clear_en), .clear_mask(board_clear_mask),
        .melt_en(gc_melt_en), .ice_set_en(gc_ice_set_en), .ice_mask(freeze_mask),
        .explode_en(gc_explode_en), .explode_row(bomb_pos[5:3]), .explode_col(bomb_pos[2:0]),
        .rotate_en(1'b0),
        .occupied(occupied), .color(cell_color), .ice(ice)
    );

    shape_rom u_s0(.idx(gc_tray0), .mask(tray_mask0), .color(tray_col0));
    shape_rom u_s1(.idx(gc_tray1), .mask(tray_mask1), .color(tray_col1));
    shape_rom u_s2(.idx(gc_tray2), .mask(tray_mask2), .color(tray_col2));

    wire [1:0] pc_sel = (gc_state == 4'd10) ? gc_check_slot : gc_sel_idx;
    wire [2:0] pc_col = (gc_state == 4'd10) ? gc_check_col : gc_cursor_col;
    wire [2:0] pc_row = (gc_state == 4'd10) ? gc_check_row : gc_cursor_row;
    wire [3:0] pc_idx = (pc_sel == 2'd0) ? gc_tray0 : (pc_sel == 2'd1) ? gc_tray1 : gc_tray2;
    shape_rom u_sel(.idx(pc_idx), .mask(pc_mask), .color());
    placement_check u_pc(
        .shape_mask(pc_mask), .cursor_col(pc_col), .cursor_row(pc_row),
        .occupied(occupied), .placed_mask(ghost_mask), .fits(ghost_fits)
    );

    freeze_ctrl u_freeze(
        .clk(clk), .rst_n(rst_n), .trigger(gc_freeze_trigger),
        .occupied(occupied), .rand(rnd), .ice_mask(freeze_mask), .valid(freeze_valid)
    );

    bomb_ctrl u_bomb(
        .clk(clk), .rst_n(rst_n), .trigger(gc_bomb_trigger), .finish(gc_bomb_finish),
        .occupied(occupied), .rand(rnd), .move_pulse(gc_bomb_move_pulse),
        .clear_mask(line_mask), .clear_valid(gc_clear_en && (n_clear != 5'd0)),
        .active(bomb_active), .pos(bomb_pos), .count(bomb_count),
        .defused(bomb_defused), .exploded(bomb_exploded)
    );

    quiz_gen #(.QUIZ_SEC(15)) u_quiz(
        .clk(clk), .rst_n(rst_n), .start(gc_quiz_start),
        .submit(pulse[4] && (gc_state == 4'd6)), .tick(tick), .rand(rnd), .ans(SW[3:0]),
        .active(quiz_active), .a(qa), .b(qb), .op(qop), .result(qresult),
        .time_left(quiz_time), .correct(quiz_correct), .wrong(quiz_wrong), .timeout(quiz_timeout)
    );

    game_ctrl u_gc(
        .clk(clk), .rst_n(rst_n), .tick(tick),
        .pulse_u(pulse[0]), .pulse_d(pulse[2]), .pulse_l(pulse[1]), .pulse_r(pulse[3]), .pulse_c(pulse[4]),
        .sel_sw(SW[1:0]), .ans_sw(SW[3:0]), .start_grade(SW[14:12]),
        .ghost_mask(ghost_mask), .ghost_fits(ghost_fits),
        .clear_mask(line_mask), .n_clear(n_clear), .occupied(occupied), .ice(ice),
        .freeze_mask(freeze_mask), .freeze_valid(freeze_valid),
        .bomb_active(bomb_active), .bomb_defused(bomb_defused), .bomb_exploded(bomb_exploded),
        .quiz_correct(quiz_correct), .quiz_wrong(quiz_wrong), .quiz_timeout(quiz_timeout),
        .move_zero(move_zero), .ice_zero(ice_zero),
        .score(score), .grade(grade), .rand(rnd),
        .state(gc_state), .cursor_col(gc_cursor_col), .cursor_row(gc_cursor_row),
        .slot_used(gc_slot_used), .sel_idx(gc_sel_idx),
        .place_en(gc_place_en), .place_color(gc_place_color),
        .clear_en(gc_clear_en), .clear_mask_out(gc_clear_mask_out),
        .melt_en(gc_melt_en), .ice_set_en(gc_ice_set_en), .explode_en(gc_explode_en),
        .score_load_en(gc_score_load_en), .score_load_val(gc_score_load_val),
        .score_add_en(gc_score_add_en), .score_add_amt(gc_score_add_amt),
        .score_sub_en(gc_score_sub_en), .score_sub_amt(gc_score_sub_amt),
        .lvl_chk_en(gc_lvl_chk_en), .lvl_demote_en(gc_lvl_demote_en),
        .freeze_trigger(gc_freeze_trigger), .bomb_trigger(gc_bomb_trigger),
        .bomb_finish(gc_bomb_finish), .bomb_move_pulse(gc_bomb_move_pulse),
        .quiz_start(gc_quiz_start), .lfsr_advance(gc_lfsr_advance),
        .move_load(gc_move_load), .move_en(gc_move_en), .ice_load(gc_ice_load), .ice_en(gc_ice_en),
        .start_load(gc_start_load),
        .tray0(gc_tray0), .tray1(gc_tray1), .tray2(gc_tray2),
        .final_grade(gc_final_grade), .check_col(gc_check_col), .check_row(gc_check_row),
        .check_slot(gc_check_slot)
    );

    renderer u_render(
        .clk(clk), .rst_n(rst_n), .x(vx), .y(vy), .video_on(video_on), .screen(gc_state),
        .occupied(occupied), .color(cell_color), .ice(ice),
        .ghost_mask(ghost_mask), .ghost_fits(ghost_fits),
        .bomb_active(bomb_active), .bomb_pos(bomb_pos), .bomb_count(bomb_count),
        .sel_sw(SW[1:0]), .slot_used(gc_slot_used),
        .cursor_col(gc_cursor_col), .cursor_row(gc_cursor_row),
        .tray_mask0(tray_mask0), .tray_mask1(tray_mask1), .tray_mask2(tray_mask2),
        .tray_color0(tray_col0), .tray_color1(tray_col1), .tray_color2(tray_col2),
        .score(score), .grade(grade), .move_time(move_val[5:0]), .ice_time(ice_val[5:0]),
        .qa(qa), .qb(qb), .qop(qop), .qans(SW[3:0]), .quiz_time(quiz_time),
        .final_grade(gc_final_grade),
        .vga_r(VGA_R), .vga_g(VGA_G), .vga_b(VGA_B)
    );
    assign VGA_HS = hs;
    assign VGA_VS = vs;

    seg7_driver #(.DIV(16)) u_seg(
        .clk(clk), .rst_n(rst_n), .score(score), .grade(grade),
        .move_time(move_val[5:0]), .bomb_count(bomb_count), .bomb_active(bomb_active),
        .an(AN), .seg({seg_ca,seg_cb,seg_cc,seg_cd,seg_ce,seg_cf,seg_cg}), .dp(seg_dp)
    );
    assign CA = seg_ca; assign CB = seg_cb; assign CC = seg_cc; assign CD = seg_cd;
    assign CE = seg_ce; assign CF = seg_cf; assign CG = seg_cg; assign DP = seg_dp;

    reg [4:0] btn_latch;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) btn_latch <= 5'd0;
        else btn_latch <= btn_latch | pulse;
    end
    reg [23:0] blink;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) blink <= 24'd0;
        else blink <= blink + 24'd1;
    end
    assign LED[4:0] = (5'd2 << grade) - 5'd1;
    assign LED[12:5] = {btn_latch, 3'b000};
    assign LED[13] = |ice;
    assign LED[14] = bomb_active;
    assign LED[15] = (gc_state == 4'd14) ? 1'b1 :
                     (gc_state == 4'd15) ? blink[23] : 1'b0;
endmodule
