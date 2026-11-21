module tb_line_clear;
    reg [63:0] occ = 0, ice = 0;
    wire [63:0] cm;
    wire [4:0] n;
    reg fail = 0;
    line_clear dut(.occupied(occ), .ice(ice), .clear_mask(cm), .n(n));
    initial begin
        occ = 64'hFF << 24; ice = 0; #1;
        if (cm !== (64'hFF << 24) || n !== 5'd1) fail = 1;
        occ = 64'hFF << 32; ice = 64'h1 << 32; #1;
        if (cm !== 64'd0 || n !== 5'd0) fail = 1;
        occ = 64'hFFFFFFFFFFFFFFFF; ice = 0; #1;
        if (cm !== occ || n !== 5'd16) fail = 1;
        if (fail) $display("FAIL line_clear"); else $display("PASS line_clear");
        $finish;
    end
endmodule
