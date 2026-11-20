module tb_clk_gen;
    reg clk_in = 0;
    reg rst_n = 0;
    wire clk_out, locked;
    integer i, highs, lows;
    reg [7:0] seen;
    clk_gen dut(.clk_in(clk_in), .rst_n(rst_n), .clk_out(clk_out), .locked(locked));
    always #5 clk_in = ~clk_in;
    initial begin
        seen = 8'd0; highs = 0; lows = 0;
        repeat (2) @(posedge clk_in);
        rst_n = 1;
        for (i = 0; i < 8; i = i + 1) begin
            @(posedge clk_in);
            #1 seen = {seen[6:0], clk_out};
        end
        for (i = 0; i < 8; i = i + 1) begin
            if (seen[i]) highs = highs + 1; else lows = lows + 1;
        end
        if (highs != 4 || lows != 4 || locked !== 1'b1)
            $display("FAIL clk_gen: duty %d/%d locked %b", highs, lows, locked);
        else
            $display("PASS clk_gen");
        $finish;
    end
endmodule
