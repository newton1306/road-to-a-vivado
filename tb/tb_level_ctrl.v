module tb_level_ctrl;
    reg clk = 0, rst_n = 0, chk_en = 0, demote_en = 0, start_load = 0;
    reg [2:0] start_grade = 0;
    reg [13:0] score = 0;
    wire [2:0] grade;
    wire [13:0] floor;
    wire move_en, ice_en, bomb_en;
    reg fail = 0;
    level_ctrl dut(.clk(clk), .rst_n(rst_n), .chk_en(chk_en), .demote_en(demote_en),
        .start_load(start_load), .start_grade(start_grade), .score(score), .grade(grade),
        .floor(floor), .move_en(move_en), .ice_en(ice_en), .bomb_en(bomb_en));
    always #5 clk = ~clk;
    task step; begin @(posedge clk); #1; end endtask
    initial begin
        rst_n = 0; start_grade = 3'd2; #1; repeat (2) @(negedge clk); rst_n = 1;
        if (grade !== 3'd0) fail = 1;
        start_load = 1; @(posedge clk); #1; @(negedge clk); start_load = 0;
        if (grade !== 3'd2 || floor !== 14'd400 || !move_en || !bomb_en || ice_en) fail = 1;

        start_grade = 3'd0; start_load = 1; step; start_load = 0;
        if (grade !== 3'd0 || floor !== 14'd0 || move_en || bomb_en || ice_en) fail = 1;

        start_grade = 3'd3; start_load = 1; step; start_load = 0;
        if (grade !== 3'd3 || floor !== 14'd750) fail = 1;

        score = 14'd1200; chk_en = 1; step; chk_en = 0;
        if (grade !== 3'd4 || !ice_en) fail = 1;
        demote_en = 1; step; demote_en = 0;
        if (grade !== 3'd3 || floor !== 14'd750) fail = 1;

        if (fail) $display("FAIL level_ctrl"); else $display("PASS level_ctrl");
        $finish;
    end
endmodule
