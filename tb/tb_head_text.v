module tb_head_text;
    reg [3:0] screen = 0;
    reg [5:0] bc = 0;
    reg [3:0] br = 0;
    reg [13:0] score = 0;
    reg [1:0] qop = 0;
    reg [3:0] qa = 0, qb = 0;
    wire [7:0] ch;
    reg fail = 0;
    head_text dut(.screen(screen), .bc(bc), .br(br), .score(score),
        .qop(qop), .qa(qa), .qb(qb), .ch(ch));

    task ck; input [3:0] s; input [5:0] c; input [3:0] r; input [7:0] e; begin
        screen = s; bc = c; br = r; #1;
        if (ch !== e) fail = 1;
    end endtask

    initial begin
        score = 14'd1234;
        // play score, big row 0
        ck(4'd1, 6'd1, 4'd0, 8'h53);
        ck(4'd1, 6'd7, 4'd0, 8'h31);
        ck(4'd1, 6'd8, 4'd0, 8'h32);
        ck(4'd1, 6'd9, 4'd0, 8'h33);
        ck(4'd1, 6'd10, 4'd0, 8'h34);
        // no score on start screen
        ck(4'd13, 6'd1, 4'd0, 8'h20);
        ck(4'd13, 6'd15, 4'd4, 8'h52);
        ck(4'd13, 6'd23, 4'd4, 8'h41);
        // quiz title and question
        ck(4'd6, 6'd10, 4'd4, 8'h42);
        ck(4'd6, 6'd29, 4'd4, 8'h5A);
        qa = 4'hA; qb = 4'h6; qop = 2'd2;
        ck(4'd6, 6'd11, 4'd6, 8'h31);
        ck(4'd6, 6'd12, 4'd6, 8'h30);
        ck(4'd6, 6'd13, 4'd6, 8'h31);
        ck(4'd6, 6'd14, 4'd6, 8'h30);
        ck(4'd6, 6'd16, 4'd6, 8'h58);
        ck(4'd6, 6'd17, 4'd6, 8'h4F);
        ck(4'd6, 6'd18, 4'd6, 8'h52);
        ck(4'd6, 6'd20, 4'd6, 8'h30);
        ck(4'd6, 6'd21, 4'd6, 8'h31);
        ck(4'd6, 6'd22, 4'd6, 8'h31);
        ck(4'd6, 6'd23, 4'd6, 8'h30);
        ck(4'd6, 6'd25, 4'd6, 8'h3D);
        ck(4'd6, 6'd27, 4'd6, 8'h3F);
        // game over / win
        ck(4'd14, 6'd15, 4'd5, 8'h47);
        ck(4'd15, 6'd14, 4'd5, 8'h59);
        ck(4'd15, 6'd25, 4'd5, 8'h41);
        // titles do not leak
        ck(4'd1, 6'd15, 4'd5, 8'h20);
        ck(4'd1, 6'd15, 4'd4, 8'h20);

        if (fail) $display("FAIL head_text"); else $display("PASS head_text");
        $finish;
    end
endmodule
