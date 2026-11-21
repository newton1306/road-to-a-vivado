module seg7_driver #(parameter DIV = 16) (
    input  wire clk,
    input  wire rst_n,
    input  wire [13:0] score,
    input  wire [2:0] grade,
    input  wire [5:0] move_time,
    input  wire [3:0] bomb_count,
    input  wire bomb_active,
    output reg  [7:0] an,
    output reg  [6:0] seg,
    output reg  dp
);
    wire [3:0] sth, shu, ste, son;
    wire [3:0] mte, mon;
    bin2bcd u_score(.bin(score), .th(sth), .hu(shu), .te(ste), .on(son));
    bin2bcd u_move(.bin({8'd0, move_time}), .th(), .hu(), .te(mte), .on(mon));

    reg [15:0] presc;
    reg [2:0] dig;
    reg [3:0] digit;
    reg [6:0] gseg;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            presc <= 16'd0;
            dig <= 3'd0;
        end else if (presc == 16'd0) begin
            dig <= dig + 3'd1;
            presc <= DIV - 1;
        end else begin
            presc <= presc - 16'd1;
        end
    end
    always @(*) begin
        case (dig)
            3'd0: digit = mon;
            3'd1: digit = mte;
            3'd2: digit = (grade == 3'd0) ? 4'ha :
                          (grade == 3'd1) ? 4'hb :
                          (grade == 3'd2) ? 4'hc :
                          (grade == 3'd3) ? 4'hd : 4'he;
            3'd3: digit = bomb_active ? bomb_count : 4'hf;
            3'd4: digit = son;
            3'd5: digit = ste;
            3'd6: digit = shu;
            3'd7: digit = sth;
        endcase
        case (digit)
            4'h0: gseg = 7'b0000001;
            4'h1: gseg = 7'b1001111;
            4'h2: gseg = 7'b0010010;
            4'h3: gseg = 7'b0000110;
            4'h4: gseg = 7'b1001100;
            4'h5: gseg = 7'b0100100;
            4'h6: gseg = 7'b0100000;
            4'h7: gseg = 7'b0001111;
            4'h8: gseg = 7'b0000000;
            4'h9: gseg = 7'b0000100;
            4'ha: gseg = 7'b0111000;
            4'hb: gseg = 7'b1000010;
            4'hc: gseg = 7'b0110001;
            4'hd: gseg = 7'b1100000;
            4'he: gseg = 7'b0001000;
            4'hf: gseg = 7'b1111111;
        endcase
        an = 8'hff;
        an[dig] = 1'b0;
        seg = gseg;
        dp = 1'b1;
    end
endmodule
