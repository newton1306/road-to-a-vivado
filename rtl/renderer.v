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

    wire [7:0] tch;
    text_layer u_text (
        .screen(screen), .cc(cc), .cr(cr), .score(score), .grade(grade),
        .move_time(move_time), .bomb_count(bomb_count), .ice_time(ice_time),
        .qa(qa), .qb(qb), .qop(qop), .qans(qans), .quiz_time(quiz_time),
        .final_grade(final_grade), .ch(tch)
    );
    wire [7:0] fbits;
    font_rom u_font(.ch(tch), .row(py), .bits(fbits));
    wire text_pix = fbits[7 - px];
    wire text_zone = (cr <= 5'd18) || (cr >= 5'd21 && cr <= 5'd27);

    function [11:0] pal; input [2:0] c;
        begin
            case (c)
                3'd0: pal = 12'h000;
                3'd1: pal = 12'h0f0;
                3'd2: pal = 12'hf00;
                3'd3: pal = 12'h6cf;
                3'd4: pal = 12'he70;
                3'd5: pal = 12'hd3d;
                3'd6: pal = 12'h248;
                3'd7: pal = 12'hee0;
            endcase
        end
    endfunction

    wire inb = (x >= 192 && x < 448 && y >= 64 && y < 320);
    wire [2:0] bcol = x[9:5] - 6'd6;
    wire [2:0] brow = y[9:5] - 6'd2;
    wire [5:0] cell_id = brow * 8 + bcol;
    wire [2:0] cellx = x[4:0];
    wire [2:0] celly = y[4:0];
    wire grid = (cellx == 5'd0) || (celly == 5'd0);
    wire occ_cell = occupied[cell_id];
    wire ice_cell = ice[cell_id];
    wire ghost_cell = ghost_mask[cell_id] && (screen == 4'd1);
    wire ghost_edge = (cellx <= 5'd2 || cellx >= 5'd29 || celly <= 5'd2 || celly >= 5'd29);
    wire bomb_cell = bomb_active && (cell_id == bomb_pos);
    wire bomb_ring = (cellx >= 5'd6 && cellx <= 5'd25 && celly >= 5'd6 && celly <= 5'd25);

    wire in_top = (y >= 8 && y < 40);
    wire [3:0] box_i = (x >= 368 && x < 488) ? ((x - 368) / 24) : 4'hf;
    wire box_here = (box_i < 5) && in_top && (x[4:0] < 24);
    wire box_sel = box_here && (box_i == grade);

    wire in_tray = (y >= 352 && y < 448 && x >= 160 && x < 480);
    wire [1:0] slot = (x < 256) ? 2'd0 : (x < 368) ? 2'd1 : 2'd2;
    wire [9:0] sx = x - ((slot == 2'd0) ? 10'd160 : (slot == 2'd1) ? 10'd272 : 10'd384);
    wire [9:0] sy = y - 10'd352;
    wire slot_border = (sx < 3 || sx >= 93 || sy < 3 || sy >= 93);
    wire slot_sel = (sel_sw == slot) && (slot < 3);
    wire [24:0] tmask = (slot == 2'd0) ? tray_mask0 : (slot == 2'd1) ? tray_mask1 : tray_mask2;
    wire [2:0] tcol = (slot == 2'd0) ? tray_color0 : (slot == 2'd1) ? tray_color1 : tray_color2;
    wire [2:0] tsx = (sx - 8) >> 4;
    wire [2:0] tsy = (sy - 8) >> 4;
    wire shape_on = (sx >= 8 && sx < 88 && sy >= 8 && sy < 88) && tmask[tsy * 5 + tsx] && (slot < 3);

    wire in_quiz = (screen == 4'd6) && (x >= 112 && x < 528 && y >= 120 && y < 360);
    wire quiz_border = in_quiz && (x < 116 || x >= 524 || y < 124 || y >= 356);

    reg [11:0] rgb;
    always @(*) begin
        rgb = 12'hccc;
        if (y < 8 || y >= 472 || x < 8 || x >= 632) rgb = 12'h222;
        if (in_top) rgb = 12'hddd;
        if (box_here) rgb = box_sel ? 12'h36f : 12'h9c9;
        if (in_quiz) rgb = 12'hfdd;
        if (quiz_border) rgb = 12'hf00;
        if (inb) begin
            rgb = grid ? 12'h999 : 12'heee;
            if (occ_cell) rgb = pal(color[cell_id * 3 +: 3]);
            if (ice_cell) rgb = 12'h6cf;
            if (bomb_cell && bomb_ring) rgb = 12'hf00;
            if (ghost_cell) rgb = ghost_edge ? (ghost_fits ? 12'h0f0 : 12'hf00) : 12'hddd;
        end
        if (in_tray) begin
            rgb = 12'hddd;
            if (slot_border) rgb = slot_sel ? 12'hee0 : 12'h777;
            if (shape_on) rgb = pal(tcol);
            if (slot_used[slot]) rgb = (slot_border) ? rgb : 12'hbbb;
        end
        if (text_zone && text_pix) rgb = (screen == 4'd6) ? 12'h400 : 12'h111;
        if (screen == 4'd15) rgb = 12'h9cf;
        if (screen == 4'd14) rgb = 12'h888;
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
