module tb_lfsr16;
    reg clk = 0, rst_n = 0, advance = 0;
    reg [15:0] seed = 16'h1234;
    wire [15:0] q;
    reg [15:0] first;
    reg fail = 0;
    lfsr16 #(.SEED(16'h1234)) dut(.clk(clk), .rst_n(rst_n), .advance(advance), .seed(seed), .q(q));
    always #5 clk = ~clk;
    initial begin
        rst_n = 0; repeat (2) @(negedge clk); rst_n = 1; #1;
        if (q !== 16'h1234) fail = 1;
        @(negedge clk); advance = 1; @(posedge clk); #1; first = q;
        if (first === 16'h1234) fail = 1;
        @(posedge clk); #1;
        if (q === first) fail = 1;
        if (fail) $display("FAIL lfsr16"); else $display("PASS lfsr16");
        $finish;
    end
endmodule
