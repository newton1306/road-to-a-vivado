module shape_rom (
    input  wire [3:0] idx,
    output reg  [24:0] mask,
    output reg  [2:0] color
);
    always @(*) begin
        case (idx)
            4'd0:  begin mask = 25'h0000063; color = 3'd4; end
            4'd1:  begin mask = 25'h000000F; color = 3'd6; end
            4'd2:  begin mask = 25'h0008421; color = 3'd6; end
            4'd3:  begin mask = 25'h0001C21; color = 3'd5; end
            4'd4:  begin mask = 25'h0001C84; color = 3'd5; end
            4'd5:  begin mask = 25'h0000847; color = 3'd7; end
            4'd6:  begin mask = 25'h0001CE7; color = 3'd4; end
            4'd7:  begin mask = 25'h0000007; color = 3'd1; end
            4'd8:  begin mask = 25'h0000421; color = 3'd6; end
            4'd9:  begin mask = 25'h0000001; color = 3'd7; end
            4'd10: begin mask = 25'h0000003; color = 3'd4; end
            4'd11: begin mask = 25'h0000021; color = 3'd6; end
            4'd12: begin mask = 25'h0000066; color = 3'd5; end
            4'd13: begin mask = 25'h00000C3; color = 3'd7; end
            4'd14: begin mask = 25'h00008E2; color = 3'd5; end
            4'd15: begin mask = 25'h00000E7; color = 3'd4; end
        endcase
    end
endmodule
