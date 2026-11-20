module tb_input_conditioner;
    reg clk = 0;
    reg rst_n = 0;
    reg [4:0] btn = 5'd0;
    wire [4:0] pulse;
    integer i, count;
    input_conditioner #(.DEBOUNCE_CYCLES(4)) dut(.clk(clk), .rst_n(rst_n), .btn(btn), .pulse(pulse));
    always #5 clk = ~clk;
    task automatic hold(input integer n);
        integer k;
        for (k = 0; k < n; k = k + 1) @(posedge clk);
    endtask
    initial begin
        rst_n = 0; btn = 5'd0; count = 0;
        repeat (3) @(posedge clk);
        rst_n = 1;
        btn[0] = 1'b1;
        for (i = 0; i < 20; i = i + 1) begin
            @(posedge clk);
            if (pulse[0]) count = count + 1;
            if (i == 5) btn[0] = 1'b0;
            if (i == 7) btn[0] = 1'b1;
            if (i == 9) btn[0] = 1'b0;
        end
        if (count != 1)
            $display("FAIL input_conditioner: pulses=%d expected 1", count);
        else
            $display("PASS input_conditioner");
        $finish;
    end
endmodule
