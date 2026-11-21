module tb_text_layer;
    reg [3:0] screen = 0;
    reg [6:0] cc = 0;
    reg [4:0] cr = 0;
    reg [13:0] score = 14'd1234;
    reg [2:0] grade = 3'd3, final_grade = 0;
    reg [5:0] move_time = 20, ice_time = 0;
    reg [3:0] bomb_count = 0, qa = 0, qb = 0, qans = 0;
    reg [1:0] qop = 0;
    reg [6:0] quiz_time = 0;
    wire [7:0] ch;
    reg fail = 0;
    text_layer dut(.screen(screen), .cc(cc), .cr(cr), .score(score), .grade(grade),
        .move_time(move_time), .bomb_count(bomb_count), .ice_time(ice_time),
        .qa(qa), .qb(qb), .qop(qop), .qans(qans), .quiz_time(quiz_time),
        .final_grade(final_grade), .ch(ch));
    initial begin
        screen = 0; cr = 5'd1; cc = 7'd3; #1;
 if (ch !== 8'h53) fail = 1;
        cc = 7'd9; #1;
 if (ch !== 8'h31) fail = 1;
        cc = 7'd12; #1;
 if (ch !== 8'h34) fail = 1;
        screen = 4'd6; cr = 5'd12; cc = 7'd35; qop = 2'd2; #1;
 if (ch !== 8'h58) fail = 1;
        screen = 4'd15; cr = 5'd10; cc = 7'd25; #1;
 if (ch !== 8'h59) fail = 1;
        if (fail) $display("FAIL text_layer"); else $display("PASS text_layer");
        $finish;
    end
endmodule
