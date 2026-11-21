module tb_freeze_ctrl;
    reg clk = 0, rst_n = 0, trigger = 0;
    reg [63:0] occupied = 0;
    reg [15:0] rand = 0;
    wire [63:0] ice_mask;
    wire valid, done;
    integer n, i, guard;
    reg fail = 0;
    freeze_ctrl dut(
        .clk(clk), .rst_n(rst_n), .trigger(trigger),
        .occupied(occupied), .rand(rand),
        .ice_mask(ice_mask), .valid(valid), .done(done)
    );
    always #5 clk = ~clk;
    initial begin
        rst_n = 0; repeat (2) @(negedge clk); rst_n = 1;

        occupied = 64'h0000000000000015; rand = 16'd0;
        @(negedge clk); trigger = 1; @(posedge clk); @(negedge clk); trigger = 0;
        guard = 0;
        while (!done && guard < 80) begin @(posedge clk); #1; guard = guard + 1; end
        n = 0;
        for (i = 0; i < 64; i = i + 1) if (ice_mask[i]) n = n + 1;
        if (!done || !valid || n != 3 || (ice_mask & ~occupied) != 0) fail = 1;

        occupied = 64'h1;
        @(negedge clk); trigger = 1; @(posedge clk); @(negedge clk); trigger = 0;
        guard = 0;
        while (!done && guard < 80) begin @(posedge clk); #1; guard = guard + 1; end
        if (!done || valid) fail = 1;

        if (fail) $display("FAIL freeze_ctrl"); else $display("PASS freeze_ctrl");
        $finish;
    end
endmodule
