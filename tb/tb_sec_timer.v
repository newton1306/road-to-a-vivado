module tb_sec_timer;
    reg clk = 0, rst_n = 0, load = 0, en = 0, tick = 0;
    wire zero;
    wire [7:0] value;
    reg fail = 0;
    integer i;
    sec_timer #(.START(4)) dut(.clk(clk), .rst_n(rst_n), .load(load), .en(en), .tick(tick), .zero(zero), .value(value));
    always #5 clk = ~clk;
    task step; begin @(posedge clk); #1; end endtask
    initial begin
        rst_n = 0; repeat (2) @(posedge clk); #1; rst_n = 1;
        if (value !== 8'd4) fail = 1;
        en = 1;
        for (i = 0; i < 4; i = i + 1) begin tick = 1; step; tick = 0; step; end
        if (!zero || value !== 8'd0) fail = 1;
        load = 1; step; load = 0;
        if (value !== 8'd4) fail = 1;
        if (fail) $display("FAIL sec_timer"); else $display("PASS sec_timer");
        $finish;
    end
endmodule
