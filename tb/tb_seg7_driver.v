module tb_seg7_driver;
    reg clk = 0, rst_n = 0;
    reg [13:0] score = 0;
    reg [2:0] grade = 0;
    reg [5:0] move_time = 0;
    reg move_en = 0;
    reg [3:0] bomb_count = 0;
    reg bomb_active = 0;
    wire [7:0] an;
    wire [6:0] seg;
    wire dp;
    integer i;
    reg onehot_ok = 1;
    reg [6:0] cap [0:7];

    seg7_driver #(.DIV(4)) dut(
        .clk(clk), .rst_n(rst_n), .score(score), .grade(grade),
        .move_time(move_time), .move_en(move_en),
        .bomb_count(bomb_count), .bomb_active(bomb_active),
        .an(an), .seg(seg), .dp(dp)
    );
    always #5 clk = ~clk;

    initial begin
        rst_n = 0; repeat (2) @(negedge clk); rst_n = 1;
        // score=1234, grade=B(3 -> 'b'), move_time=17 (move_en=1), bomb=5 (active=1)
        score = 14'd1234; grade = 3'd3; move_time = 6'd17; move_en = 1'b1;
        bomb_count = 4'd5; bomb_active = 1'b1;
        for (i = 0; i < 64; i = i + 1) begin
            @(posedge clk); #1;
            if ((~an & ((~an) - 8'd1)) != 8'd0) onehot_ok = 0;
            if (!an[7]) cap[7] = seg;
            if (!an[6]) cap[6] = seg;
            if (!an[5]) cap[5] = seg;
            if (!an[4]) cap[4] = seg;
            if (!an[3]) cap[3] = seg;
            if (!an[2]) cap[2] = seg;
            if (!an[1]) cap[1] = seg;
            if (!an[0]) cap[0] = seg;
        end
        // Verify exact Nexys A7 digit ordering:
        // AN7='1', AN6='7', AN5='b', AN4='5', AN3='1', AN2='2', AN1='3', AN0='4'
        if (!onehot_ok ||
            cap[7] !== 7'b1001111 || // 1
            cap[6] !== 7'b0001111 || // 7
            cap[5] !== 7'b1100000 || // b
            cap[4] !== 7'b0100100 || // 5
            cap[3] !== 7'b1001111 || // 1
            cap[2] !== 7'b0010010 || // 2
            cap[1] !== 7'b0000110 || // 3
            cap[0] !== 7'b1001100)   // 4
            $display("FAIL seg7_driver: oh=%b d7=%b d5=%b d4=%b d0=%b", onehot_ok, cap[7], cap[5], cap[4], cap[0]);
        else
            $display("PASS seg7_driver");
        $finish;
    end
endmodule
