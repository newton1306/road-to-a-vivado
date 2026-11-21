module tb_bin2bcd;
    reg [13:0] bin = 0;
    wire [3:0] th, hu, te, on;
    reg fail = 0;
    bin2bcd dut(.bin(bin), .th(th), .hu(hu), .te(te), .on(on));
    initial begin
        bin = 14'd1234; #1;
        if ({th,hu,te,on} !== 16'h1234) fail = 1;
        bin = 14'd9999; #1;
        if ({th,hu,te,on} !== 16'h9999) fail = 1;
        bin = 14'd7; #1;
        if ({th,hu,te,on} !== 16'h0007) fail = 1;
        if (fail) $display("FAIL bin2bcd"); else $display("PASS bin2bcd");
        $finish;
    end
endmodule
