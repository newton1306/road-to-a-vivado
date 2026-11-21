module renderer (
    input  wire clk,
    input  wire rst_n,
    input  wire [9:0] x,
    input  wire [9:0] y,
    input  wire video_on,
    input  wire [3:0] screen,
    input  wire [63:0] occupied,
    input  wire [191:0] color,
    input  wire [63:0] ice,
    input  wire [63:0] ghost_mask,
    input  wire ghost_fits,
    input  wire bomb_active,
    input  wire [5:0] bomb_pos,
    input  wire [3:0] bomb_count,
    input  wire [1:0] sel_sw,
    input  wire [2:0] slot_used,
    input  wire [2:0] cursor_col,
    input  wire [2:0] cursor_row,
    input  wire [24:0] tray_mask0,
    input  wire [24:0] tray_mask1,
    input  wire [24:0] tray_mask2,
    input  wire [2:0] tray_color0,
    input  wire [2:0] tray_color1,
    input  wire [2:0] tray_color2,
    input  wire [13:0] score,
    input  wire [2:0] grade,
    input  wire [5:0] move_time,
    input  wire [5:0] ice_time,
    input  wire [3:0] qa,
    input  wire [3:0] qb,
    input  wire [1:0] qop,
    input  wire [3:0] qans,
    input  wire [6:0] quiz_time,
    input  wire [2:0] final_grade,
    output reg  [3:0] vga_r,
    output reg  [3:0] vga_g,
    output reg  [3:0] vga_b
);
    wire [6:0] cc = x[9:3];
    wire [4:0] cr = y[8:4];
    wire [2:0] px = x[2:0];
    wire [3:0] py = y[3:0];

    wire play = (screen != 4'd6) && (screen != 4'd13) &&
                (screen != 4'd14) && (screen != 4'd15);
    wire sel_none = (sel_sw == 2'd3);
    wire sel_used = sel_none ? 1'b1 : slot_used[sel_sw];

    function [11:0] pal; input [2:0] c;
        begin
            case (c)
                3'd0: pal = 12'h000;
                3'd1: pal = 12'h4c8;
                3'd2: pal = 12'he54;
                3'd3: pal = 12'h9df;
                3'd4: pal = 12'hfa4;
                3'd5: pal = 12'hd8e;
                3'd6: pal = 12'h37c;
                3'd7: pal = 12'hfe4;
                default: pal = 12'h000;
            endcase
        end
    endfunction

    function [11:0] light; input [11:0] c;
        reg [3:0] r, g, b;
        begin
            r = c[11:8] + 4'd2; if (r > 4'd15) r = 4'd15;
            g = c[7:4]  + 4'd2; if (g > 4'd15) g = 4'd15;
            b = c[3:0]  + 4'd2; if (b > 4'd15) b = 4'd15;
            light = {r, g, b};
        end
    endfunction

    function [11:0] dark; input [11:0] c;
        reg [3:0] r, g, b;
        begin
            r = (c[11:8] > 4'd2) ? c[11:8] - 4'd2 : 4'd0;
            g = (c[7:4]  > 4'd2) ? c[7:4]  - 4'd2 : 4'd0;
            b = (c[3:0]  > 4'd2) ? c[3:0]  - 4'd2 : 4'd0;
            dark = {r, g, b};
        end
    endfunction

    function corner_cut;
        input [9:0] px, py, x0, y0, x1, y1;
        input [3:0] rad;
        reg [9:0] dx, dy, tx, ty, rr2;
        begin
            corner_cut = 1'b0;
            if (px >= x0 && px <= x1 && py >= y0 && py <= y1) begin
                dx = ((px - x0) < (x1 - px)) ? (px - x0) : (x1 - px);
                dy = ((py - y0) < (y1 - py)) ? (py - y0) : (y1 - py);
                if (dx < {6'd0, rad} && dy < {6'd0, rad}) begin
                    tx = {6'd0, rad} - {6'd0, dx[3:0]};
                    ty = {6'd0, rad} - {6'd0, dy[3:0]};
                    rr2 = {6'd0, rad} * {6'd0, rad};
                    if ((tx * tx + ty * ty) > rr2)
                        corner_cut = 1'b1;
                end
            end
        end
    endfunction

    function diamond;
        input [9:0] px, py, cx, cy;
        input [2:0] rr;
        reg [9:0] dx, dy;
        begin
            dx = (px > cx) ? (px - cx) : (cx - px);
            dy = (py > cy) ? (py - cy) : (cy - py);
            diamond = ((dx + dy) <= {7'd0, rr});
        end
    endfunction

    wire [7:0] tch;
    text_layer u_text (
        .screen(screen), .cc(cc), .cr(cr), .score(score), .grade(grade),
        .move_time(move_time), .bomb_count(bomb_count), .ice_time(ice_time),
        .qa(qa), .qb(qb), .qop(qop), .qans(qans), .quiz_time(quiz_time),
        .final_grade(final_grade), .sel_sw(sel_sw), .slot_used(slot_used), .ch(tch)
    );
    wire [7:0] fbits;
    font_rom u_font(.ch(tch), .row(py), .bits(fbits));
    wire text_pix = fbits[7 - px];

    wire [9:0] yb = (y >= 10'd12) ? (y - 10'd12) : 10'd0;
    wire [4:0] br5 = yb >> 5;
    wire br_ok = (y >= 10'd12) && (br5 < 5'd15);
    wire [3:0] br = br5[3:0];
    wire [5:0] bc = x[9:4];
    wire [3:0] hrow = (yb >> 1) & 4'hf;
    wire [2:0] hcol = x[3:1];
    wire [7:0] hch, hbits;
    head_text u_head(.screen(screen), .bc(bc), .br(br), .score(score),
        .qop(qop), .qa(qa), .qb(qb), .ch(hch));
    font_rom u_hfont(.ch(hch), .row(hrow), .bits(hbits));
    wire head_pix = br_ok && hbits[7 - hcol];

    wire [11:0] text_color = (screen == 4'd13) ? 12'hfff :
                             (screen == 4'd6)  ? 12'h611 :
                             (screen == 4'd14) ? 12'h211 :
                             (screen == 4'd15) ? 12'h025 : 12'h111;
    wire [11:0] head_color = (screen == 4'd13) ? 12'hfff :
                             (screen == 4'd6)  ? 12'h711 :
                             (screen == 4'd14) ? 12'ha00 :
                             (screen == 4'd15) ? 12'h037 : 12'h111;

    wire [11:0] start_bg = {4'h1, 4'h2 + {1'b0, y[8:6]}, 4'h9};
    wire [11:0] win_bg = {4'h9, 4'hc, 4'hf - {2'b00, y[8:7]}};
    wire over_dot = (x[4:0] == y[4:0]);
    wire conf_a = diamond(x, y, 10'd64,  10'd96,  3'd4) ||
                  diamond(x, y, 10'd566, 10'd112, 3'd5) ||
                  diamond(x, y, 10'd96,  10'd408, 3'd4);
    wire conf_b = diamond(x, y, 10'd556, 10'd392, 3'd6) ||
                  diamond(x, y, 10'd200, 10'd56,  3'd3) ||
                  diamond(x, y, 10'd456, 10'd430, 3'd3);

    wire cut_start = corner_cut(x, y, 10'd88, 10'd80, 10'd551, 10'd420, 4'd12);
    wire in_start = (screen == 4'd13) && (x >= 88 && x <= 551 && y >= 80 && y <= 420) && !cut_start;
    wire cut_start_sh = corner_cut(x, y, 10'd94, 10'd86, 10'd557, 10'd426, 4'd12);
    wire in_start_sh = (screen == 4'd13) && (x >= 94 && x <= 557 && y >= 86 && y <= 426) && !cut_start_sh;
    wire start_border = in_start && (x < 92 || x > 547 || y < 84 || y > 416);
    wire start_ul = (x >= 280 && x <= 359 && y >= 160 && y <= 162);

    wire cut_top = corner_cut(x, y, 10'd8, 10'd8, 10'd631, 10'd47, 4'd8);
    wire in_top = (x >= 8 && x <= 631 && y >= 8 && y <= 47) && !cut_top;
    wire top_border = in_top && (x < 11 || x > 628 || y < 10 || y > 45);
    wire top_accent = in_top && (y >= 44 && y <= 46) && x >= 12 && x <= 627;

    wire cut_stat = corner_cut(x, y, 10'd16, 10'd72, 10'd183, 10'd231, 4'd8);
    wire in_stat = (x >= 16 && x <= 183 && y >= 72 && y <= 231) && !cut_stat;
    wire stat_border = in_stat && (x < 19 || x > 180 || y < 75 || y > 228);
    wire stat_accent = in_stat && x >= 16 && x <= 20 && y >= 76 && y <= 227;
    wire stat_div = in_stat && (y == 104 || y == 136 || y == 168 || y == 200) &&
                    x >= 24 && x <= 175;
    wire cut_stat_sh = corner_cut(x, y, 10'd21, 10'd77, 10'd188, 10'd236, 4'd8);
    wire in_stat_sh = (x >= 21 && x <= 188 && y >= 77 && y <= 236) && !cut_stat_sh;

    wire cut_leg = corner_cut(x, y, 10'd452, 10'd88, 10'd628, 10'd232, 4'd10);
    wire in_leg = (x >= 452 && x <= 628 && y >= 88 && y <= 232) && !cut_leg;
    wire leg_border = in_leg && (x < 455 || x > 625 || y < 91 || y > 229);
    wire cut_leg_sh = corner_cut(x, y, 10'd457, 10'd93, 10'd633, 10'd237, 4'd10);
    wire in_leg_sh = (x >= 457 && x <= 633 && y >= 93 && y <= 237) && !cut_leg_sh;

    wire cut_tray = corner_cut(x, y, 10'd152, 10'd344, 10'd488, 10'd460, 4'd12);
    wire in_trayp = (x >= 152 && x <= 488 && y >= 344 && y <= 460) && !cut_tray;
    wire tray_border = in_trayp && (x < 155 || x > 485 || y < 347 || y > 457);
    wire cut_tray_sh = corner_cut(x, y, 10'd158, 10'd350, 10'd494, 10'd466, 4'd12);
    wire in_tray_sh = (x >= 158 && x <= 494 && y >= 350 && y <= 466) && !cut_tray_sh;

    wire [1:0] slot = (x < 256) ? 2'd0 : (x < 368) ? 2'd1 : 2'd2;
    wire [9:0] sx0 = (slot == 2'd0) ? 10'd160 : (slot == 2'd1) ? 10'd272 : 10'd384;
    wire cut_slot = corner_cut(x, y, sx0, 10'd352, sx0 + 10'd95, 10'd447, 4'd10);
    wire in_slot = (x >= sx0 && x <= sx0 + 95 && y >= 352 && y <= 447) && !cut_slot;
    wire slot_border = in_slot && (x < sx0 + 3 || x > sx0 + 92 || y < 355 || y > 444);
    wire [9:0] sx = x - sx0;
    wire [9:0] sy = y - 10'd352;
    wire slot_sel = (sel_sw == slot) && !slot_used[slot];
    wire slot_off = slot_used[slot];
    wire [24:0] tmask = (slot == 2'd0) ? tray_mask0 :
                        (slot == 2'd1) ? tray_mask1 : tray_mask2;
    wire [2:0] tcol = (slot == 2'd0) ? tray_color0 :
                      (slot == 2'd1) ? tray_color1 : tray_color2;
    wire [2:0] tsx = (sx - 10'd8) >> 4;
    wire [2:0] tsy = (sy - 10'd8) >> 4;
    wire [4:0] tidx = tsy * 3'd5 + tsx;
    wire shape_on = in_slot && sx >= 8 && sx < 88 && sy >= 8 && sy < 88 &&
                    tmask[tidx] && !slot_off;

    wire inb = (x >= 192 && x < 448 && y >= 64 && y < 320);
    wire [2:0] bcol = x[9:5] - 3'd6;
    wire [2:0] brow = y[9:5] - 3'd2;
    wire [5:0] cell_id = {brow, bcol};
    wire [4:0] cellx = x[4:0];
    wire [4:0] celly = y[4:0];
    wire grid = (cellx == 5'd0) || (celly == 5'd0);
    wire [2:0] cidx = color[cell_id * 3 +: 3];
    wire [11:0] cpal = pal(cidx);
    wire block_area = cellx >= 5'd1 && celly >= 5'd1;
    wire block_light = (cellx == 5'd1) || (celly == 5'd1);
    wire block_dark = (cellx == 5'd31) || (celly == 5'd31);
    wire occ_cell = occupied[cell_id];
    wire ice_cell = ice[cell_id];
    wire ghost_show = (screen == 4'd1) && !sel_none && !sel_used;
    wire ghost_cell = ghost_mask[cell_id] && ghost_show;
    wire cursor_cell = (screen == 4'd1) && (cell_id == {cursor_row, cursor_col});
    wire cursor_frame = cursor_cell &&
                        (cellx <= 5'd2 || cellx >= 5'd29 || celly <= 5'd2 || celly >= 5'd29);
    wire bomb_cell = bomb_active && (cell_id == bomb_pos);
    wire bomb_ring = (cellx >= 6 && cellx <= 25 && celly >= 6 && celly <= 25) &&
                     !(cellx >= 12 && cellx <= 19 && celly >= 12 && celly <= 19);
    wire bomb_core = (cellx >= 13 && cellx <= 18 && celly >= 13 && celly <= 18);

    wire cut_board = corner_cut(x, y, 10'd190, 10'd62, 10'd449, 10'd321, 4'd4);
    wire in_board = (x >= 190 && x <= 449 && y >= 62 && y <= 321) && !cut_board;
    wire board_border = in_board && (x < 193 || x > 446 || y < 65 || y > 318);
    wire cut_board_sh = corner_cut(x, y, 10'd194, 10'd66, 10'd453, 10'd325, 4'd4);
    wire in_board_sh = (x >= 194 && x <= 453 && y >= 66 && y <= 325) && !cut_board_sh;

    wire [3:0] box_i = (x < 392) ? 4'd0 : (x < 416) ? 4'd1 :
                       (x < 440) ? 4'd2 : (x < 464) ? 4'd3 : 4'd4;
    wire [9:0] bx0 = 10'd368 + {6'd0, box_i} * 10'd24;
    wire [9:0] bx = x - bx0;
    wire cut_box = corner_cut(x, y, bx0, 10'd9, bx0 + 10'd21, 10'd28, 4'd5);
    wire box_here = (x >= 368 && x < 488 && y >= 9 && y <= 28) &&
                    bx < 22 && !cut_box;
    wire box_sel = box_here && (box_i == grade);
    wire box_border = box_here && (bx < 2 || bx > 19 || y < 11 || y > 26);

    wire prof_cap = (x >= 489 && x <= 497 && y >= 9 && y <= 11);
    wire prof_head = (x >= 490 && x <= 496 && y >= 12 && y <= 18) &&
                     !((x <= 490 || x >= 496) && (y <= 12 || y >= 18));
    wire prof_body = (x >= 492 && x <= 493 && y >= 19 && y <= 28);
    wire prof_arms = (x >= 488 && x <= 497 && y >= 20 && y <= 21);
    wire prof_legs = (y >= 28 && y <= 35) &&
                     ((x >= 492 && x <= 493) ||
                      (x == 490 + (y - 28)) || (x == 495 - (y - 28)));
    wire prof_book = (x >= 497 && x <= 503 && y >= 22 && y <= 26);

    wire ice_icon = (x >= 456 && x <= 471 && y >= 96 && y <= 111);
    wire ice_ring = ice_icon && (x < 458 || x > 469 || y < 98 || y > 109);
    wire ice_cross = ice_icon && ((x >= 462 && x <= 465) || (y >= 102 && y <= 105));
    wire bomb_icon = (x >= 456 && x <= 471 && y >= 128 && y <= 143);
    wire bomb_ring_i = bomb_icon && (x < 458 || x > 469 || y < 130 || y > 141);
    wire ghost_icon = (x >= 456 && x <= 471 && y >= 160 && y <= 175);
    wire ghost_ring = ghost_icon && (x < 458 || x > 469 || y < 162 || y > 173);
    wire melt_icon = (x >= 456 && x <= 471 && y >= 192 && y <= 207);
    wire melt_ring = melt_icon && (x < 458 || x > 469 || y < 194 || y > 205);
    wire melt_line = melt_icon && (y >= 199 && y <= 200) && x >= 460 && x <= 467;

    wire gbadge = (screen == 4'd6) && (x >= 524 && x <= 604 && y >= 8 && y <= 40);
    wire gbadge_border = gbadge && (x < 527 || x > 601 || y < 11 || y > 37);

    wire cut_quiz = corner_cut(x, y, 10'd112, 10'd120, 10'd527, 10'd359, 4'd14);
    wire in_quiz = (screen == 4'd6) && (x >= 112 && x <= 527 && y >= 120 && y <= 359) && !cut_quiz;
    wire quiz_border = in_quiz && (x < 116 || x > 523 || y < 124 || y > 355);
    wire quiz_head = in_quiz && !quiz_border && y >= 124 && y <= 164;
    wire quiz_div = in_quiz && !quiz_border && (y == 164 || y == 165);
    wire cut_quiz_sh = corner_cut(x, y, 10'd118, 10'd126, 10'd533, 10'd365, 4'd14);
    wire in_quiz_sh = (screen == 4'd6) && (x >= 118 && x <= 533 && y >= 126 && y <= 365) && !cut_quiz_sh;
    wire [9:0] qbar_x = 10'd136 + {3'd0, quiz_time} * 7'd24;
    wire quiz_bar_bg = in_quiz && x >= 136 && x <= 503 && y >= 336 && y <= 344;
    wire quiz_bar = quiz_bar_bg && (x < qbar_x);

    wire cut_over = corner_cut(x, y, 10'd152, 10'd144, 10'd487, 10'd303, 4'd12);
    wire in_over = (screen == 4'd14) && (x >= 152 && x <= 487 && y >= 144 && y <= 303) && !cut_over;
    wire over_border = in_over && (x < 156 || x > 483 || y < 148 || y > 299);
    wire over_head = in_over && !over_border && y >= 156 && y <= 196;
    wire over_div = in_over && !over_border && (y == 196 || y == 197);
    wire cut_over_sh = corner_cut(x, y, 10'd158, 10'd150, 10'd493, 10'd309, 4'd12);
    wire in_over_sh = (screen == 4'd14) && (x >= 158 && x <= 493 && y >= 150 && y <= 309) && !cut_over_sh;

    wire cut_win = corner_cut(x, y, 10'd120, 10'd140, 10'd519, 10'd339, 4'd14);
    wire in_win = (screen == 4'd15) && (x >= 120 && x <= 519 && y >= 140 && y <= 339) && !cut_win;
    wire win_border = in_win && (x < 124 || x > 515 || y < 144 || y > 335);
    wire win_head = in_win && !win_border && y >= 152 && y <= 196;
    wire win_div = in_win && !win_border && (y == 196 || y == 197);
    wire cut_win_sh = corner_cut(x, y, 10'd126, 10'd146, 10'd525, 10'd345, 4'd14);
    wire in_win_sh = (screen == 4'd15) && (x >= 126 && x <= 525 && y >= 146 && y <= 345) && !cut_win_sh;
    wire [9:0] sdx = (x > 319) ? (x - 319) : (319 - x);
    wire [9:0] sdy = (y > 157) ? (y - 157) : (157 - y);
    wire star = (x >= 300 && x <= 338 && y >= 145 && y <= 169) && (sdx + sdy <= 10);

    wire letter_sel = text_pix && play && box_here && box_sel;

    reg [11:0] rgb;
    always @(*) begin
        rgb = 12'hfed;
        if (x < 8 || x >= 632 || y < 8 || y >= 472) rgb = 12'h123;

        if (screen == 4'd13) rgb = start_bg;
        if (screen == 4'd6)  rgb = 12'hfdf;
        if (screen == 4'd14) begin
            rgb = 12'h445;
            if (over_dot) rgb = 12'h334;
        end
        if (screen == 4'd15) begin
            rgb = win_bg;
            if (conf_a) rgb = 12'hfe4;
            if (conf_b) rgb = 12'hf8e;
        end

        if (in_start_sh) rgb = 12'h135;
        if (in_start) rgb = start_border ? 12'h68a : 12'h246;
        if (in_start && start_ul) rgb = 12'h47a;

        if (play) begin
            if (in_stat_sh) rgb = 12'hdcb;
            if (in_stat) begin
                if (stat_border) rgb = 12'hbbd;
                else if (stat_accent) rgb = 12'h47a;
                else if (stat_div) rgb = 12'hddc;
                else rgb = 12'hffe;
            end
            if (in_leg_sh) rgb = 12'hdcb;
            if (in_leg) rgb = leg_border ? 12'hddc : 12'hfee;

            if (in_board_sh) rgb = 12'hccb;
            if (in_board) rgb = board_border ? 12'h47a : 12'hfed;

            if (in_top) rgb = top_border ? 12'hfef : 12'heef;
            if (top_accent) rgb = 12'h47a;

            if (box_here) rgb = box_border ? 12'h9ac : (box_sel ? 12'h36f : 12'hdfe);
            if (prof_cap || prof_head || prof_body || prof_arms || prof_legs)
                rgb = 12'h111;
            if (prof_book) rgb = 12'h47a;

            if (inb) begin
                rgb = grid ? 12'hdde : 12'hfff;
                if (occ_cell && block_area)
                    rgb = block_light ? light(cpal) :
                          block_dark  ? dark(cpal) : cpal;
                if (ice_cell && block_area)
                    rgb = block_light ? 12'hcff :
                          block_dark  ? 12'h6ad : 12'h9df;
                if (ice_cell && ((cellx == 6 && celly == 6) ||
                                 (cellx == 25 && celly == 24))) rgb = 12'hfff;
                if (bomb_cell) rgb = 12'hfdd;
                if (bomb_cell && bomb_ring) rgb = 12'he33;
                if (bomb_cell && bomb_core) rgb = 12'h711;
                if (ghost_cell)
                    rgb = ghost_fits ? (block_light ? 12'hefe : 12'hcfe)
                                     : (block_light ? 12'hfee : 12'hfdd);
                if (ghost_cell && (cellx == 5'd1 || cellx == 5'd31 ||
                                   celly == 5'd1 || celly == 5'd31))
                    rgb = ghost_fits ? 12'h4a8 : 12'he55;
                if (cursor_frame) rgb = 12'h47a;
            end

            if (in_tray_sh) rgb = 12'hdcb;
            if (in_trayp) rgb = tray_border ? 12'hddc : 12'hfee;
            if (in_slot) begin
                if (slot_off) rgb = slot_border ? 12'h999 : 12'hbbb;
                else if (slot_sel) rgb = slot_border ? 12'hf90 : 12'hfff;
                else rgb = slot_border ? 12'h9ac : 12'hfff;
            end
            if (shape_on) rgb = pal(tcol);

            if (ice_icon) rgb = ice_ring ? 12'h47a : 12'h9df;
            if (ice_cross) rgb = 12'hfff;
            if (bomb_icon) rgb = bomb_ring_i ? 12'h911 : 12'he54;
            if (ghost_icon) rgb = ghost_ring ? 12'h4a8 : 12'hcfe;
            if (melt_icon) rgb = melt_ring ? 12'h47a : 12'h9df;
            if (melt_line) rgb = 12'hfff;
        end

        if (gbadge) rgb = gbadge_border ? 12'he45 : 12'hfef;

        if (in_quiz_sh) rgb = 12'hebc;
        if (in_quiz) begin
            if (quiz_border) rgb = 12'he45;
            else if (quiz_head) rgb = 12'hfdd;
            else if (quiz_div) rgb = 12'he45;
            else rgb = 12'hfef;
        end
        if (quiz_bar_bg) rgb = 12'heef;
        if (quiz_bar) rgb = (quiz_time > 7'd5) ? 12'h4c8 : 12'he45;

        if (in_over_sh) rgb = 12'h334;
        if (in_over) begin
            if (over_border) rgb = 12'hd55;
            else if (over_head) rgb = 12'hfdd;
            else if (over_div) rgb = 12'hd55;
            else rgb = 12'hffe;
        end

        if (in_win_sh) rgb = 12'h68a;
        if (in_win) begin
            if (win_border) rgb = 12'h58a;
            else if (win_head) rgb = 12'hcdf;
            else if (win_div) rgb = 12'h58a;
            else rgb = 12'hbdf;
        end
        if (screen == 4'd15 && star) rgb = 12'hfe4;

        if (text_pix) rgb = letter_sel ? 12'hfff : text_color;
        if (head_pix) rgb = head_color;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            vga_r <= 4'd0; vga_g <= 4'd0; vga_b <= 4'd0;
        end else begin
            vga_r <= video_on ? rgb[11:8] : 4'd0;
            vga_g <= video_on ? rgb[7:4] : 4'd0;
            vga_b <= video_on ? rgb[3:0] : 4'd0;
        end
    end
endmodule
