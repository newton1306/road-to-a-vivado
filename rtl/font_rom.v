module font_rom (
    input  wire [7:0] ch,
    input  wire [3:0] row,
    output reg  [7:0] bits
);
    reg [34:0] glyph;
    always @(*) begin
        case (ch)
            8'h20: glyph = 35'h000000000;
            8'h21: glyph = 35'h108421004;
            8'h23: glyph = 35'h2BEA52BEA;
            8'h28: glyph = 35'h088842082;
            8'h29: glyph = 35'h208210888;
            8'h2B: glyph = 35'h0084F9080;
            8'h2C: glyph = 35'h000001088;
            8'h2D: glyph = 35'h0000F8000;
            8'h2E: glyph = 35'h000000084;
            8'h2F: glyph = 35'h044222110;
            8'h30: glyph = 35'h3A33AE62E;
            8'h31: glyph = 35'h11842108E;
            8'h32: glyph = 35'h3A211111F;
            8'h33: glyph = 35'h78217043E;
            8'h34: glyph = 35'h08CA97C42;
            8'h35: glyph = 35'h7E1E0862E;
            8'h36: glyph = 35'h1910F462E;
            8'h37: glyph = 35'h7C2222108;
            8'h38: glyph = 35'h3A317462E;
            8'h39: glyph = 35'h3A317844C;
            8'h3A: glyph = 35'h008401080;
            8'h3D: glyph = 35'h001F07C00;
            8'h3E: glyph = 35'h208208888;
            8'h3F: glyph = 35'h3A2111004;
            8'h41: glyph = 35'h3A31FC631;
            8'h42: glyph = 35'h7A31F463E;
            8'h43: glyph = 35'h3E108420F;
            8'h44: glyph = 35'h7A318C63E;
            8'h45: glyph = 35'h7E10F421F;
            8'h46: glyph = 35'h7E10F4210;
            8'h47: glyph = 35'h3E10BC62F;
            8'h48: glyph = 35'h4631FC631;
            8'h49: glyph = 35'h38842108E;
            8'h4A: glyph = 35'h1C4210A4C;
            8'h4B: glyph = 35'h4654C5251;
            8'h4C: glyph = 35'h42108421F;
            8'h4D: glyph = 35'h4775AC631;
            8'h4E: glyph = 35'h47359C631;
            8'h4F: glyph = 35'h3A318C62E;
            8'h50: glyph = 35'h7A31F4210;
            8'h51: glyph = 35'h3A318D64D;
            8'h52: glyph = 35'h7A31F5251;
            8'h53: glyph = 35'h3E107043E;
            8'h54: glyph = 35'h7C8421084;
            8'h55: glyph = 35'h46318C62E;
            8'h56: glyph = 35'h46318C544;
            8'h57: glyph = 35'h4631AD771;
            8'h58: glyph = 35'h462A22A31;
            8'h59: glyph = 35'h462A21084;
            8'h5A: glyph = 35'h7C222221F;
            8'h7C: glyph = 35'h108421084;
            default: glyph = 35'h0;
        endcase
        case (row)
            4'd0: bits = {2'b00, glyph[34:30]};
            4'd1: bits = {2'b00, glyph[29:25]};
            4'd2: bits = {2'b00, glyph[24:20]};
            4'd3: bits = {2'b00, glyph[19:15]};
            4'd4: bits = {2'b00, glyph[14:10]};
            4'd5: bits = {2'b00, glyph[9:5]};
            4'd6: bits = {2'b00, glyph[4:0]};
            4'd7: bits = 8'h00;
            4'd8: bits = 8'h00;
            4'd9: bits = 8'h00;
            4'd10: bits = 8'h00;
            4'd11: bits = 8'h00;
            4'd12: bits = 8'h00;
            4'd13: bits = 8'h00;
            4'd14: bits = 8'h00;
            4'd15: bits = 8'h00;
        endcase
    end
endmodule
