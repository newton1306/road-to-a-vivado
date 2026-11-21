module tb_font_rom;
    reg [7:0] ch = 8'h41;
    reg [3:0] row = 4'd0;
    wire [7:0] bits;
    reg fail = 0;
    font_rom dut(.ch(ch), .row(row), .bits(bits));
    initial begin
        ch = 8'h41; row = 4'd0; #1;
        if (bits !== 8'h0e) fail = 1;
        ch = 8'h30; row = 4'd6; #1;
        if (bits !== 8'h0e) fail = 1;
        ch = 8'h41; row = 4'd10; #1;
        if (bits !== 8'h00) fail = 1;
        if (fail) $display("FAIL font_rom"); else $display("PASS font_rom");
        $finish;
    end
endmodule
