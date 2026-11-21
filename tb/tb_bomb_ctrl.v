module tb_bomb_ctrl;
    reg clk = 0, rst_n = 0, trigger = 0, finish = 0, move_pulse = 0, clear_valid = 0;
    reg [63:0] occupied = 0, clear_mask = 0;
    reg [15:0] rand = 16'd0;
    wire active, defused, exploded;
    wire [5:0] pos;
    wire [3:0] count;
    reg fail = 0;
    integer i;
    bomb_ctrl dut(.clk(clk), .rst_n(rst_n), .trigger(trigger), .finish(finish),
        .occupied(occupied), .rand(rand), .move_pulse(move_pulse),
        .clear_mask(clear_mask), .clear_valid(clear_valid),
        .active(active), .pos(pos), .count(count), .defused(defused), .exploded(exploded));
    always #5 clk = ~clk;
    task step; begin @(posedge clk); #1; end endtask
    initial begin
        rst_n = 0; repeat (2) @(posedge clk); #1; rst_n = 1;
        occupied = 64'hffffffffffffffff;
        trigger = 1; step; trigger = 0;
        if (!active || count !== 4'd8) fail = 1;
        for (i = 0; i < 7; i = i + 1) begin move_pulse = 1; step; move_pulse = 0; end
        if (!active || count !== 4'd1) fail = 1;
        move_pulse = 1; step; move_pulse = 0;
        if (active || !exploded) fail = 1;
        trigger = 1; step; trigger = 0;
        if (!active) fail = 1;
        clear_mask = (64'h1 << pos); clear_valid = 1; #1;
        if (!defused) fail = 1;
        step; clear_valid = 0;
        if (active) fail = 1;
        if (fail) $display("FAIL bomb_ctrl"); else $display("PASS bomb_ctrl");
        $finish;
    end
endmodule
