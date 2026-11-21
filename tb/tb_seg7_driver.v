module tb_seg7_driver;
    reg clk = 0, rst_n = 0;
    reg [13:0] score = 0;
    reg [2:0] grade = 0;
    reg [5:0] move_time = 0;
    reg [3:0] bomb_count = 0;
    reg bomb_active = 0;
    wire [7:0] an;
    wire [6:0] seg;
    wire dp;
    integer i;
    reg saw_f, saw_one, onehot_ok;
    seg7_driver dut(.clk(clk), .rst_n(rst_n), .score(score), .grade(grade),
        .move_time(move_time), .bomb_count(bomb_count), .bomb_active(bomb_active),
        .an(an), .seg(seg), .dp(dp));
    always #5 clk = ~clk;
    initial begin
        rst_n = 0; repeat (2) @(posedge clk); rst_n = 1;
        score = 14'd1; grade = 3'd0; move_time = 6'd20; bomb_active = 0;
        saw_f = 0; saw_one = 0; onehot_ok = 1;
        for (i = 0; i < 160; i = i + 1) begin
            @(posedge clk);
            #1;
            if ((~an & ((~an) - 8'd1)) != 8'd0) onehot_ok = 0;
            if (seg == 7'b0111000) saw_f = 1;
            if (seg == 7'b0000001) saw_one = 1;
        end
        if (!saw_f || !saw_one || !onehot_ok)
            $display("FAIL seg7_driver: f=%b one=%b oh=%b", saw_f, saw_one, onehot_ok);
        else
            $display("PASS seg7_driver");
        $finish;
    end
endmodule
