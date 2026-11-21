module tb_font_rom;
    reg [7:0] ch = 8'h41;
    reg [3:0] row = 4'd0;
    wire [7:0] bits;
    reg fail = 0;
    font_rom dut(.ch(ch), .row(row), .bits(bits));
    initial begin
        // 'A' rows 3..11 hold 6x9 glyph; row 0 and row 15 are blank
        ch = 8'h41; row = 4'd0; #1;
        if (bits !== 8'h00) fail = 1;
        ch = 8'h41; row = 4'd3; #1;
        if (bits !== 8'h18) fail = 1; // ..##.. -> 0_001100_0 = 0x18
        ch = 8'h30; row = 4'd3; #1;
        if (bits !== 8'h3C) fail = 1; // .####. -> 0_011110_0 = 0x3C
        ch = 8'h41; row = 4'd15; #1;
        if (bits !== 8'h00) fail = 1;
        if (fail) $display("FAIL font_rom"); else $display("PASS font_rom");
        $finish;
    end
endmodule
