module game_ctrl (
    input  wire clk,
    input  wire rst_n,
    input  wire tick,
    input  wire pulse_u,
    input  wire pulse_d,
    input  wire pulse_l,
    input  wire pulse_r,
    input  wire pulse_c,
    input  wire [1:0] sel_sw,
    input  wire [3:0] ans_sw,
    input  wire [2:0] start_grade,
    input  wire [63:0] ghost_mask,
    input  wire ghost_fits,
    input  wire [63:0] clear_mask,
    input  wire [4:0] n_clear,
    input  wire [63:0] occupied,
    input  wire [63:0] ice,
    input  wire [63:0] freeze_mask,
    input  wire freeze_valid,
    input  wire bomb_active,
    input  wire bomb_defused,
    input  wire bomb_exploded,
    input  wire quiz_correct,
    input  wire quiz_wrong,
    input  wire quiz_timeout,
    input  wire move_zero,
    input  wire ice_zero,
    input  wire [13:0] score,
    input  wire [2:0] grade,
    input  wire [15:0] rand,
    output reg  [3:0] state,
    output reg  [2:0] cursor_col,
    output reg  [2:0] cursor_row,
    output reg  [2:0] slot_used,
    output reg  [1:0] sel_idx,
    output reg  place_en,
    output reg  [2:0] place_color,
    output reg  clear_en,
    output reg  [63:0] clear_mask_out,
    output reg  melt_en,
    output reg  ice_set_en,
    output reg  explode_en,
    output reg  score_load_en,
    output reg  [13:0] score_load_val,
    output reg  score_add_en,
    output reg  [13:0] score_add_amt,
    output reg  score_sub_en,
    output reg  [13:0] score_sub_amt,
    output reg  lvl_chk_en,
    output reg  lvl_demote_en,
    output reg  freeze_trigger,
    output reg  bomb_trigger,
    output reg  bomb_finish,
    output reg  bomb_move_pulse,
    output reg  quiz_start,
    output reg  lfsr_advance,
    output reg  move_load,
    output reg  move_en,
    output reg  ice_load,
    output reg  ice_en,
    output reg  start_load,
    output reg  [3:0] tray0,
    output reg  [3:0] tray1,
    output reg  [3:0] tray2,
    output reg  [2:0] final_grade,
    output reg  [2:0] check_col,
    output reg  [2:0] check_row,
    output reg  [1:0] check_slot
);
    localparam [3:0] S_INIT = 4'd0, S_PLAY = 4'd1, S_PLACE = 4'd2, S_CLEAR = 4'd3;
    localparam [3:0] S_BOMB = 4'd4, S_EXPLODE = 4'd5, S_QUIZ = 4'd6, S_HAZARD = 4'd7;
    localparam [3:0] S_LEVEL = 4'd8, S_REFILL = 4'd9, S_CHECK = 4'd10, S_TIMEOUT = 4'd11;
    localparam [3:0] S_MELT = 4'd12, S_START = 4'd13, S_GAMEOVER = 4'd14, S_WIN = 4'd15;

    reg [7:0] check_cnt;
    reg init_done;
    reg [5:0] move_count;
    reg [5:0] bombs_since;
    integer i;
    reg [13:0] pop;
    reg [13:0] line_pts;
    reg sel_none;
    reg sel_used;
    reg [3:0] sel_shape;

    function [13:0] floor_of; input [2:0] g;
        begin
            case (g)
                3'd0: floor_of = 14'd0;
                3'd1: floor_of = 14'd150;
                3'd2: floor_of = 14'd400;
                3'd3: floor_of = 14'd750;
                3'd4: floor_of = 14'd1200;
                default: floor_of = 14'd0;
            endcase
        end
    endfunction
    function [2:0] shape_col; input [3:0] idx;
        begin
            case (idx)
                4'd0, 4'd6, 4'd10, 4'd15: shape_col = 3'd4;
                4'd1, 4'd2, 4'd14, 4'd11: shape_col = 3'd6;
                4'd3, 4'd4, 4'd12: shape_col = 3'd5;
                4'd5, 4'd9, 4'd13: shape_col = 3'd7;
                4'd7, 4'd8, 4'd14: shape_col = 3'd1;
                default: shape_col = 3'd4;
            endcase
        end
    endfunction

    always @(*) begin
        pop = 14'd0;
        for (i = 0; i < 64; i = i + 1) if (ghost_mask[i]) pop = pop + 14'd1;
        line_pts = 14'd0;
        line_pts = {9'd0, n_clear} * {9'd0, n_clear} * 14'd10;
        sel_none = (sel_sw == 2'd3);
        sel_used = sel_none ? 1'b1 : slot_used[sel_sw];
        sel_idx = sel_sw;
        sel_shape = (sel_sw == 2'd0) ? tray0 : (sel_sw == 2'd1) ? tray1 : (sel_sw == 2'd2) ? tray2 : 4'd0;
        check_slot = check_cnt[7:6];
        check_row = check_cnt[5:3];
        check_col = check_cnt[2:0];
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_START;
            init_done <= 1'b0;
            cursor_col <= 3'd0; cursor_row <= 3'd0;
            slot_used <= 3'd0; check_cnt <= 8'd0;
            move_count <= 6'd0; bombs_since <= 6'd0;
            place_en <= 0; clear_en <= 0; clear_mask_out <= 64'd0;
            melt_en <= 0; ice_set_en <= 0; explode_en <= 0;
            score_load_en <= 0; score_load_val <= 0;
            score_add_en <= 0; score_add_amt <= 0;
            score_sub_en <= 0; score_sub_amt <= 0;
            lvl_chk_en <= 0; lvl_demote_en <= 0;
            freeze_trigger <= 0; bomb_trigger <= 0; bomb_finish <= 0;
            bomb_move_pulse <= 0; quiz_start <= 0; lfsr_advance <= 0;
            move_load <= 0; move_en <= 0; ice_load <= 0; ice_en <= 0;
            start_load <= 0;
            tray0 <= 4'd0; tray1 <= 4'd1; tray2 <= 4'd2;
            final_grade <= 3'd0; place_color <= 3'd0;
        end else begin
            place_en <= 0; clear_en <= 0; clear_mask_out <= 64'd0;
            melt_en <= 0; ice_set_en <= 0; explode_en <= 0;
            score_load_en <= 0; score_load_val <= 0;
            score_add_en <= 0; score_add_amt <= 0;
            score_sub_en <= 0; score_sub_amt <= 0;
            lvl_chk_en <= 0; lvl_demote_en <= 0;
            freeze_trigger <= 0; bomb_trigger <= 0; bomb_finish <= 0;
            bomb_move_pulse <= 0; quiz_start <= 0; lfsr_advance <= 0;
            move_load <= 0; ice_load <= 0;
            start_load <= 0;
            move_en <= (state == S_PLAY) && (grade >= 3'd1);
            ice_en <= (state == S_PLAY) && (grade == 3'd1 || grade == 3'd3 || grade == 3'd4);
            case (state)
                S_START: begin
                    start_load <= 1;
                    if (pulse_c) state <= S_INIT;
                end
                S_INIT: begin
                    if (!init_done) begin
                        clear_en <= 1; clear_mask_out <= 64'hffffffffffffffff;
                        score_load_en <= 1; score_load_val <= floor_of(start_grade);
                        slot_used <= 3'd0; check_cnt <= 8'd0;
                        move_count <= 6'd0; bombs_since <= 6'd0;
                        cursor_col <= 3'd0; cursor_row <= 3'd0;
                        tray0 <= rand[3:0]; tray1 <= rand[7:4]; tray2 <= rand[11:8];
                        lfsr_advance <= 1;
                        final_grade <= start_grade;
                        move_load <= 1; ice_load <= 1;
                        init_done <= 1'b1;
                    end else begin
                        init_done <= 1'b0;
                        state <= S_CHECK;
                    end
                end
                S_PLAY: begin
                    if (pulse_u && cursor_row > 3'd0) cursor_row <= cursor_row - 3'd1;
                    if (pulse_d && cursor_row < 3'd7) cursor_row <= cursor_row + 3'd1;
                    if (pulse_l && cursor_col > 3'd0) cursor_col <= cursor_col - 3'd1;
                    if (pulse_r && cursor_col < 3'd7) cursor_col <= cursor_col + 3'd1;
                    if (pulse_c && !sel_none && !sel_used && ghost_fits) begin
                        state <= S_PLACE;
                    end else if (move_zero && grade >= 3'd1) begin
                        state <= S_TIMEOUT;
                    end else if (ice_zero && (grade == 3'd1 || grade == 3'd3 || grade == 3'd4)) begin
                        state <= S_MELT;
                    end
                end
                S_PLACE: begin
                    place_en <= 1;
                    place_color <= shape_col(sel_shape);
                    score_add_en <= 1; score_add_amt <= pop;
                    slot_used[sel_idx] <= 1'b1;
                    bomb_move_pulse <= 1;
                    move_count <= move_count + 6'd1;
                    if (!bomb_active) bombs_since <= bombs_since + 6'd1;
                    move_load <= 1;
                    state <= S_CLEAR;
                end
                S_CLEAR: begin
                    clear_en <= 1;
                    score_add_en <= 1;
                    score_add_amt <= line_pts + (bomb_defused ? 14'd50 : 14'd0);
                    state <= S_BOMB;
                end
                S_BOMB: begin
                    if (bomb_exploded) state <= S_EXPLODE;
                    else state <= S_HAZARD;
                end
                S_EXPLODE: begin
                    explode_en <= 1;
                    bomb_finish <= 1;
                    quiz_start <= 1;
                    state <= S_QUIZ;
                end
                S_QUIZ: begin
                    if (quiz_correct) begin
                        score_add_en <= 1; score_add_amt <= 14'd30;
                        state <= S_HAZARD;
                    end else if (quiz_wrong || quiz_timeout) begin
                        lvl_demote_en <= 1;
                        score_load_en <= 1;
                        score_load_val <= floor_of((grade > 3'd0) ? grade - 3'd1 : 3'd0);
                        state <= S_HAZARD;
                    end
                end
                S_HAZARD: begin
                    if ((grade == 3'd1 || grade == 3'd3 || grade == 3'd4) &&
                        move_count >= 6'd5 && (|ice) == 1'b0 && freeze_valid) begin
                        ice_set_en <= 1;
                        ice_load <= 1;
                        move_count <= 6'd0;
                    end
                    if (grade >= 3'd2 && !bomb_active && (grade == 3'd4 || bombs_since >= 6'd3)) begin
                        bomb_trigger <= 1;
                        bombs_since <= 6'd0;
                    end
                    state <= S_LEVEL;
                end
                S_LEVEL: begin
                    lvl_chk_en <= 1;
                    if (score >= 14'd2000) state <= S_WIN;
                    else if (slot_used == 3'd7) state <= S_REFILL;
                    else state <= S_CHECK;
                end
                S_REFILL: begin
                    tray0 <= rand[3:0]; tray1 <= rand[7:4]; tray2 <= rand[11:8];
                    lfsr_advance <= 1;
                    slot_used <= 3'd0;
                    state <= S_CHECK;
                end
                S_CHECK: begin
                    if (check_cnt >= 8'd192) begin
                        state <= S_GAMEOVER;
                    end else if (check_slot < 2'd3 && !slot_used[check_slot] && ghost_fits) begin
                        check_cnt <= 8'd0;
                        state <= S_PLAY;
                    end else begin
                        check_cnt <= check_cnt + 8'd1;
                    end
                end
                S_TIMEOUT: begin
                    score_sub_en <= 1; score_sub_amt <= 14'd20;
                    move_load <= 1;
                    state <= S_PLAY;
                end
                S_MELT: begin
                    melt_en <= 1;
                    state <= S_CLEAR;
                end
                S_GAMEOVER, S_WIN: begin
                    if (pulse_c) state <= S_START;
                end
                default: state <= S_START;
            endcase
        end
    end
endmodule
