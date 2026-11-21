module tb_quiz_gen;
    reg clk = 0, rst_n = 0, start = 0, clear = 0, submit = 0, tick = 0;
    reg [15:0] rand = 16'h0000;
    reg [3:0] ans = 0;
    wire active, correct, wrong, timeout;
    wire [3:0] a, b, result;
    wire [1:0] op;
    wire [6:0] time_left;
    reg fail = 0;
    integer i, ticks_until_timeout;
    quiz_gen #(.QUIZ_SEC(15)) dut(.clk(clk), .rst_n(rst_n), .start(start), .clear(clear), .submit(submit),
        .tick(tick), .rand(rand), .ans(ans), .active(active), .a(a), .b(b), .op(op),
        .result(result), .time_left(time_left), .correct(correct), .wrong(wrong), .timeout(timeout));
    always #5 clk = ~clk;
    initial begin
        rst_n = 0; repeat (2) @(negedge clk); rst_n = 1;
        rand = {8'h00, 4'hB, 4'h6};
        @(negedge clk); start = 1; @(posedge clk); #1; @(negedge clk); start = 0;
        if (!active || a !== 4'h6 || b !== 4'hB || op !== 2'd0 || result !== 4'h2) fail = 1;
        ans = 4'h2; submit = 1; @(posedge clk); #1; @(negedge clk); submit = 0;
        if (!correct || active) fail = 1;

        rand = 16'h0200; start = 1; @(posedge clk); #1; @(negedge clk); start = 0;
        ans = 4'h1; submit = 1; @(posedge clk); #1; @(negedge clk); submit = 0;
        if (!wrong || active) fail = 1;

        start = 1; @(posedge clk); #1; @(negedge clk); start = 0;
        ticks_until_timeout = 0;
        for (i = 0; i < 15; i = i + 1) begin
            tick = 1; @(posedge clk); #1;
            ticks_until_timeout = ticks_until_timeout + 1;
            if (i < 14 && timeout) fail = 1; // must not timeout before 15th tick!
            if (i == 14 && !timeout) fail = 1; // must timeout on exact 15th tick!
            @(negedge clk); tick = 0;
        end
        if (ticks_until_timeout != 15 || active) fail = 1;

        start = 1; @(posedge clk); #1; @(negedge clk); start = 0;
        if (!active) fail = 1;
        clear = 1; @(posedge clk); #1; @(negedge clk); clear = 0;
        if (active || correct || wrong || timeout) fail = 1;

        if (fail) $display("FAIL quiz_gen"); else $display("PASS quiz_gen");
        $finish;
    end
endmodule
