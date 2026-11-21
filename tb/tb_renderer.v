module tb_renderer;
    reg clk = 0, rst_n = 0, video_on = 1;
    reg [9:0] x = 0, y = 0;
    reg [3:0] screen = 1;
    reg [63:0] occupied = 0, ice = 0, ghost_mask = 0;
    reg [191:0] color = 0;
    reg ghost_fits = 1, bomb_active = 0;
    reg [5:0] bomb_pos = 0;
    reg [3:0] bomb_count = 0;
    reg [1:0] sel_sw = 0;
    reg [2:0] slot_used = 0, cursor_col = 0, cursor_row = 0;
    reg [24:0] tm0 = 0, tm1 = 0, tm2 = 0;
    reg [2:0] tc0 = 0, tc1 = 0, tc2 = 0;
    reg [13:0] score = 0;
    reg [2:0] grade = 0, final_grade = 0;
    reg [5:0] move_time = 20, ice_time = 0;
    reg [3:0] qa = 0, qb = 0, qans = 0;
    reg [1:0] qop = 0;
    reg [6:0] quiz_time = 0;
    wire [3:0] vr, vg, vb;
    reg fail = 0;
    renderer dut(.clk(clk), .rst_n(rst_n), .x(x), .y(y), .video_on(video_on), .screen(screen),
        .occupied(occupied), .color(color), .ice(ice), .ghost_mask(ghost_mask), .ghost_fits(ghost_fits),
        .bomb_active(bomb_active), .bomb_pos(bomb_pos), .bomb_count(bomb_count),
        .sel_sw(sel_sw), .slot_used(slot_used), .cursor_col(cursor_col), .cursor_row(cursor_row),
        .tray_mask0(tm0), .tray_mask1(tm1), .tray_mask2(tm2),
        .tray_color0(tc0), .tray_color1(tc1), .tray_color2(tc2),
        .score(score), .grade(grade), .move_time(move_time), .ice_time(ice_time),
        .qa(qa), .qb(qb), .qop(qop), .qans(qans), .quiz_time(quiz_time), .final_grade(final_grade),
        .vga_r(vr), .vga_g(vg), .vga_b(vb));
    always #5 clk = ~clk;
    task step; begin @(posedge clk); #1; end endtask
    initial begin
        rst_n = 0; repeat (2) @(posedge clk); #1; rst_n = 1;
        screen = 4'd1; sel_sw = 2'd3;
        x = 10'd10; y = 10'd300; video_on = 1; step;
        if (vr !== 4'hf || vg !== 4'he || vb !== 4'hd) fail = 1;
        occupied = 64'h1; color[2:0] = 3'd2; x = 10'd200; y = 10'd70; step;
        if (vr !== 4'he || vg !== 4'h5 || vb !== 4'h4) fail = 1;
        ice = 64'h1; step;
        if (vr !== 4'h9 || vg !== 4'hd || vb !== 4'hf) fail = 1;
        screen = 4'd13; x = 10'd248; y = 10'd140; step;
        if (vr !== 4'hf || vg !== 4'hf || vb !== 4'hf) fail = 1;
        x = 10'd240; step;
        if (vr !== 4'h2 || vg !== 4'h4 || vb !== 4'h6) fail = 1;
        if (fail) $display("FAIL renderer"); else $display("PASS renderer");
        $finish;
    end
endmodule
