module tb_score_unit;
    reg clk = 0, rst_n = 0;
    reg [13:0] floor = 0, load_val = 0, add_amt = 0, sub_amt = 0;
    reg load_en = 0, add_en = 0, sub_en = 0;
    wire [13:0] score;
    reg fail = 0;
    score_unit dut(.clk(clk), .rst_n(rst_n), .floor(floor), .load_en(load_en),
        .load_val(load_val), .add_en(add_en), .add_amt(add_amt),
        .sub_en(sub_en), .sub_amt(sub_amt), .score(score));
    always #5 clk = ~clk;
    task step; begin @(posedge clk); #1; end endtask
    initial begin
        rst_n = 0; repeat (2) @(posedge clk); #1; rst_n = 1; #1;
        add_en = 1; add_amt = 14'd10; step; add_en = 0; #1;
        if (score !== 14'd10) fail = 1;
        add_en = 1; add_amt = 14'd9999; step; add_en = 0; #1;
        if (score !== 14'd9999) fail = 1;
        floor = 14'd150; sub_en = 1; sub_amt = 14'd20; step; sub_en = 0; #1;
        if (score !== 14'd9979) fail = 1;
        load_en = 1; load_val = 14'd160; step; load_en = 0; #1;
        if (score !== 14'd160) fail = 1;
        sub_en = 1; sub_amt = 14'd20; step; sub_en = 0; #1;
        if (score !== 14'd150) fail = 1;
        if (fail) $display("FAIL score_unit"); else $display("PASS score_unit");
        $finish;
    end
endmodule
