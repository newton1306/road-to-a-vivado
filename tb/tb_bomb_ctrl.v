module tb_bomb_ctrl;
    reg clk = 0, rst_n = 0, trigger = 0, finish = 0, rotate_en = 0, move_pulse = 0, clear_valid = 0;
    reg [63:0] occupied = 0, clear_mask = 0;
    reg [15:0] rand = 16'd0;
    wire active, defused, exploded;
    wire [5:0] pos;
    wire [3:0] count;
    reg fail = 0;
    integer i;
    bomb_ctrl dut(.clk(clk), .rst_n(rst_n), .trigger(trigger), .finish(finish), .rotate_en(rotate_en),
        .occupied(occupied), .rand(rand), .move_pulse(move_pulse),
        .clear_mask(clear_mask), .clear_valid(clear_valid),
        .active(active), .pos(pos), .count(count), .defused(defused), .exploded(exploded));
    always #5 clk = ~clk;
    task step; begin @(negedge clk); end endtask
    initial begin
        rst_n = 0; repeat (2) step; rst_n = 1;
        // Full board skips spawn
        occupied = 64'hffffffffffffffff;
        trigger = 1; @(posedge clk); #1; @(negedge clk); trigger = 0;
        if (active) fail = 1;

        // Normal spawn on empty board
        occupied = 64'd0; rand = 16'd0;
        trigger = 1; @(posedge clk); #1; @(negedge clk); trigger = 0;
        if (!active || count !== 4'd8 || pos !== 6'd0) fail = 1;

        // Rotate 90 CW: (0,0) -> (0,7) = pos 7
        rotate_en = 1; @(posedge clk); #1; @(negedge clk); rotate_en = 0;
        if (pos !== 6'd7) fail = 1;

        // 8 moves down to 0 -> exploded stays asserted until finish
        for (i = 0; i < 8; i = i + 1) begin
            move_pulse = 1; @(posedge clk); #1; @(negedge clk); move_pulse = 0;
        end
        if (!active || count !== 4'd0 || !exploded) fail = 1;
        finish = 1; @(posedge clk); #1; @(negedge clk); finish = 0;
        if (active || exploded) fail = 1;

        // Defuse on last move (count == 0, then clear_valid)
        trigger = 1; @(posedge clk); #1; @(negedge clk); trigger = 0;
        for (i = 0; i < 8; i = i + 1) begin
            move_pulse = 1; @(posedge clk); #1; @(negedge clk); move_pulse = 0;
        end
        clear_mask = (64'h1 << pos); clear_valid = 1; #1;
        if (!defused || exploded) fail = 1;
        @(posedge clk); #1; @(negedge clk); clear_valid = 0;
        if (active) fail = 1;

        if (fail) $display("FAIL bomb_ctrl"); else $display("PASS bomb_ctrl");
        $finish;
    end
endmodule
