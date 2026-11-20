module tb_tick_gen;
    reg clk = 0;
    reg rst_n = 0;
    wire tick;
    integer cyc, ticks, first, second;
    tick_gen #(.TICK_CYCLES(10)) dut(.clk(clk), .rst_n(rst_n), .tick(tick));
    always #5 clk = ~clk;
    initial begin
        cyc = 0; ticks = 0; first = -1; second = -1;
        repeat (2) @(posedge clk);
        rst_n = 1;
        while (ticks < 3 && cyc < 100) begin
            @(posedge clk);
            cyc = cyc + 1;
            if (tick) begin
                if (ticks == 0) first = cyc;
                if (ticks == 1) second = cyc;
                ticks = ticks + 1;
            end
        end
        if (ticks < 3 || (second - first) != 10)
            $display("FAIL tick_gen: ticks=%d period=%d", ticks, second - first);
        else
            $display("PASS tick_gen");
        $finish;
    end
endmodule
