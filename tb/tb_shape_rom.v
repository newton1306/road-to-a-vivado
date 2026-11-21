module tb_shape_rom;
    reg [3:0] idx = 0;
    wire [24:0] mask;
    wire [2:0] color;
    reg fail = 0;
    shape_rom dut(.idx(idx), .mask(mask), .color(color));
    initial begin
        idx = 4'd0; #1;
        if (mask !== 25'h63) fail = 1;
        idx = 4'd2; #1;
        if (mask !== 25'h8421) fail = 1;
        idx = 4'd9; #1;
        if (mask !== 25'h1) fail = 1;
        if (fail) $display("FAIL shape_rom"); else $display("PASS shape_rom");
        $finish;
    end
endmodule
