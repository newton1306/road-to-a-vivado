module text_layer (
    input  wire [3:0] screen,
    input  wire [6:0] cc,
    input  wire [4:0] cr,
    input  wire [13:0] score,
    input  wire [2:0] grade,
    input  wire [5:0] move_time,
    input  wire [3:0] bomb_count,
    input  wire [5:0] ice_time,
    input  wire [3:0] qa,
    input  wire [3:0] qb,
    input  wire [1:0] qop,
    input  wire [3:0] qans,
    input  wire [6:0] quiz_time,
    input  wire [2:0] final_grade,
    output reg  [7:0] ch
);
    wire [3:0] sth, shu, ste, son;
    wire [3:0] mte, mon, ite, ion, qte, qon;
    wire [3:0] bte, bon;
    bin2bcd u_score(.bin(score), .th(sth), .hu(shu), .te(ste), .on(son));
    bin2bcd u_move(.bin({8'd0,move_time}), .th(), .hu(), .te(mte), .on(mon));
    bin2bcd u_bomb(.bin({10'd0,bomb_count}), .th(), .hu(), .te(bte), .on(bon));
    bin2bcd u_ice(.bin({8'd0,ice_time}), .th(), .hu(), .te(ite), .on(ion));
    bin2bcd u_quiz(.bin({7'd0,quiz_time}), .th(), .hu(), .te(qte), .on(qon));
    function [7:0] str8; input [63:0] s; input [2:0] i;
        case (i)
            3'd0: str8 = s[63:56]; 3'd1: str8 = s[55:48];
            3'd2: str8 = s[47:40]; 3'd3: str8 = s[39:32];
            3'd4: str8 = s[31:24]; 3'd5: str8 = s[23:16];
            3'd6: str8 = s[15:8];  3'd7: str8 = s[7:0];
        endcase
    endfunction
    function [7:0] adig; input [3:0] d;
        begin adig = (d < 4'd10) ? {4'h3, d} : 8'h3F; end
    endfunction
    function [7:0] ahex; input [3:0] v;
        begin ahex = (v < 4'd10) ? {4'h3, v} : {4'h4, v - 4'd10}; end
    endfunction
    function [7:0] gletter; input [2:0] g;
        begin
            case (g)
                3'd0: gletter = 8'h46; 3'd1: gletter = 8'h44;
                3'd2: gletter = 8'h43; 3'd3: gletter = 8'h42; 3'd4: gletter = 8'h41;
                default: gletter = 8'h3F;
            endcase
        end
    endfunction
    always @(*) begin
        ch = 8'h20;
        if (screen == 4'd0 && cr == 5'd1 && cc >= 7'd3 && cc < 7'd8) ch = str8(64'h53434F5245202020, cc - 7'd3);
        if (screen == 4'd0 && cr == 5'd3 && cc >= 7'd3 && cc < 7'd8) ch = str8(64'h4752414445202020, cc - 7'd3);
        if (screen == 4'd0 && cr == 5'd4 && cc >= 7'd3 && cc < 7'd11) ch = str8(64'h4E4558543A204120, cc - 7'd3);
        if (screen == 4'd0 && cr == 5'd4 && cc >= 7'd11 && cc < 7'd18) ch = str8(64'h4154203132303020, cc - 7'd11);
        if (screen == 4'd0 && cr == 5'd6 && cc >= 7'd3 && cc < 7'd11) ch = str8(64'h4D4F56452054494D, cc - 7'd3);
        if (screen == 4'd0 && cr == 5'd6 && cc >= 7'd11 && cc < 7'd12) ch = str8(64'h4520202020202020, cc - 7'd11);
        if (screen == 4'd0 && cr == 5'd7 && cc >= 7'd3 && cc < 7'd8) ch = str8(64'h424F4D423A202020, cc - 7'd3);
        if (screen == 4'd0 && cr == 5'd8 && cc >= 7'd3 && cc < 7'd11) ch = str8(64'h494345204D454C54, cc - 7'd3);
        if (screen == 4'd0 && cr == 5'd8 && cc >= 7'd11 && cc < 7'd15) ch = str8(64'h5320494E20202020, cc - 7'd11);
        if (screen == 4'd0 && cr == 5'd21 && cc >= 7'd20 && cc < 7'd26) ch = str8(64'h736C6F7420302020, cc - 7'd20);
        if (screen == 4'd0 && cr == 5'd21 && cc >= 7'd35 && cc < 7'd43) ch = str8(64'h736C6F7420312028, cc - 7'd35);
        if (screen == 4'd0 && cr == 5'd21 && cc >= 7'd43 && cc < 7'd51) ch = str8(64'h73656C6563746564, cc - 7'd43);
        if (screen == 4'd0 && cr == 5'd21 && cc >= 7'd51 && cc < 7'd52) ch = str8(64'h2920202020202020, cc - 7'd51);
        if (screen == 4'd0 && cr == 5'd21 && cc >= 7'd52 && cc < 7'd58) ch = str8(64'h736C6F7420322020, cc - 7'd52);
        if (screen == 4'd0 && cr == 5'd1 && cc >= 7'd46 && cc < 7'd47) ch = str8(64'h4620202020202020, cc - 7'd46);
        if (screen == 4'd0 && cr == 5'd1 && cc >= 7'd49 && cc < 7'd50) ch = str8(64'h4420202020202020, cc - 7'd49);
        if (screen == 4'd0 && cr == 5'd1 && cc >= 7'd52 && cc < 7'd53) ch = str8(64'h4320202020202020, cc - 7'd52);
        if (screen == 4'd0 && cr == 5'd1 && cc >= 7'd55 && cc < 7'd56) ch = str8(64'h4220202020202020, cc - 7'd55);
        if (screen == 4'd0 && cr == 5'd1 && cc >= 7'd58 && cc < 7'd59) ch = str8(64'h4120202020202020, cc - 7'd58);
        if (screen == 4'd0 && cr == 5'd1 && cc >= 7'd64 && cc < 7'd68) ch = str8(64'h50524F4620202020, cc - 7'd64);
        if (screen == 4'd6 && cr == 5'd1 && cc >= 7'd3 && cc < 7'd8) ch = str8(64'h53434F5245202020, cc - 7'd3);
        if (screen == 4'd6 && cr == 5'd1 && cc >= 7'd66 && cc < 7'd71) ch = str8(64'h4752414445202020, cc - 7'd66);
        if (screen == 4'd6 && cr == 5'd9 && cc >= 7'd25 && cc < 7'd33) ch = str8(64'h424F4D4220455850, cc - 7'd25);
        if (screen == 4'd6 && cr == 5'd9 && cc >= 7'd33 && cc < 7'd41) ch = str8(64'h4C4F44454421204C, cc - 7'd33);
        if (screen == 4'd6 && cr == 5'd9 && cc >= 7'd41 && cc < 7'd49) ch = str8(64'h4F47494320515549, cc - 7'd41);
        if (screen == 4'd6 && cr == 5'd9 && cc >= 7'd49 && cc < 7'd50) ch = str8(64'h5A20202020202020, cc - 7'd49);
        if (screen == 4'd6 && cr == 5'd12 && cc >= 7'd45 && cc < 7'd48) ch = str8(64'h3D203F2020202020, cc - 7'd45);
        if (screen == 4'd6 && cr == 5'd14 && cc >= 7'd28 && cc < 7'd36) ch = str8(64'h594F555220414E53, cc - 7'd28);
        if (screen == 4'd6 && cr == 5'd14 && cc >= 7'd36 && cc < 7'd44) ch = str8(64'h5745522028535733, cc - 7'd36);
        if (screen == 4'd6 && cr == 5'd14 && cc >= 7'd44 && cc < 7'd52) ch = str8(64'h20544F2053573029, cc - 7'd44);
        if (screen == 4'd6 && cr == 5'd14 && cc >= 7'd52 && cc < 7'd53) ch = str8(64'h3A20202020202020, cc - 7'd52);
        if (screen == 4'd6 && cr == 5'd15 && cc >= 7'd34 && cc < 7'd42) ch = str8(64'h54494D45204C4546, cc - 7'd34);
        if (screen == 4'd6 && cr == 5'd15 && cc >= 7'd42 && cc < 7'd44) ch = str8(64'h543A202020202020, cc - 7'd42);
        if (screen == 4'd6 && cr == 5'd16 && cc >= 7'd30 && cc < 7'd38) ch = str8(64'h5052455353204254, cc - 7'd30);
        if (screen == 4'd6 && cr == 5'd16 && cc >= 7'd38 && cc < 7'd46) ch = str8(64'h4E4320544F205355, cc - 7'd38);
        if (screen == 4'd6 && cr == 5'd16 && cc >= 7'd46 && cc < 7'd50) ch = str8(64'h424D495420202020, cc - 7'd46);
        if (screen == 4'd6 && cr == 5'd18 && cc >= 7'd28 && cc < 7'd36) ch = str8(64'h636F72726563743A, cc - 7'd28);
        if (screen == 4'd6 && cr == 5'd18 && cc >= 7'd36 && cc < 7'd44) ch = str8(64'h202B3330207C2077, cc - 7'd36);
        if (screen == 4'd6 && cr == 5'd18 && cc >= 7'd44 && cc < 7'd52) ch = str8(64'h726F6E673A206472, cc - 7'd44);
        if (screen == 4'd6 && cr == 5'd18 && cc >= 7'd52 && cc < 7'd54) ch = str8(64'h6F70202020202020, cc - 7'd52);
        if (screen == 4'd15 && cr == 5'd10 && cc >= 7'd25 && cc < 7'd33) ch = str8(64'h594F5520474F5420, cc - 7'd25);
        if (screen == 4'd15 && cr == 5'd10 && cc >= 7'd33 && cc < 7'd37) ch = str8(64'h414E204120202020, cc - 7'd33);
        if (screen == 4'd15 && cr == 5'd14 && cc >= 7'd28 && cc < 7'd36) ch = str8(64'h5052455353204254, cc - 7'd28);
        if (screen == 4'd15 && cr == 5'd14 && cc >= 7'd36 && cc < 7'd44) ch = str8(64'h4E4320544F205354, cc - 7'd36);
        if (screen == 4'd15 && cr == 5'd14 && cc >= 7'd44 && cc < 7'd47) ch = str8(64'h4152542020202020, cc - 7'd44);
        if (screen == 4'd14 && cr == 5'd10 && cc >= 7'd28 && cc < 7'd36) ch = str8(64'h47414D45204F5645, cc - 7'd28);
        if (screen == 4'd14 && cr == 5'd10 && cc >= 7'd36 && cc < 7'd37) ch = str8(64'h5220202020202020, cc - 7'd36);
        if (screen == 4'd14 && cr == 5'd14 && cc >= 7'd28 && cc < 7'd36) ch = str8(64'h5052455353204254, cc - 7'd28);
        if (screen == 4'd14 && cr == 5'd14 && cc >= 7'd36 && cc < 7'd44) ch = str8(64'h4E4320544F205354, cc - 7'd36);
        if (screen == 4'd14 && cr == 5'd14 && cc >= 7'd44 && cc < 7'd47) ch = str8(64'h4152542020202020, cc - 7'd44);
        if (screen == 4'd0 && cr == 5'd1 && cc >= 7'd9 && cc <= 7'd12)
            case (cc - 7'd9)
                2'd0: ch = adig(sth); 2'd1: ch = adig(shu);
                2'd2: ch = adig(ste); 2'd3: ch = adig(son);
            endcase
        if (screen == 4'd6 && cr == 5'd1 && cc >= 7'd11 && cc <= 7'd14)
            case (cc - 7'd11)
                2'd0: ch = adig(sth); 2'd1: ch = adig(shu);
                2'd2: ch = adig(ste); 2'd3: ch = adig(son);
            endcase
        if (screen == 4'd0 && cr == 5'd3 && cc == 7'd9) ch = gletter(grade);
        if (screen == 4'd6 && cr == 5'd1 && cc == 7'd72) ch = gletter(grade);
        if (screen == 4'd0 && cr == 5'd6 && cc == 7'd13) ch = adig(mte);
        if (screen == 4'd0 && cr == 5'd6 && cc == 7'd14) ch = adig(mon);
        if (screen == 4'd0 && cr == 5'd7 && cc == 7'd9) ch = adig(bte);
        if (screen == 4'd0 && cr == 5'd7 && cc == 7'd10) ch = adig(bon);
        if (screen == 4'd0 && cr == 5'd8 && cc == 7'd16) ch = adig(ite);
        if (screen == 4'd0 && cr == 5'd8 && cc == 7'd17) ch = adig(ion);
        if (screen == 4'd6 && cr == 5'd12 && cc >= 7'd30 && cc <= 7'd33) ch = ahex(qa >> ((3 - (cc - 7'd30)) * 4));
        if (screen == 4'd6 && cr == 5'd12 && cc >= 7'd40 && cc <= 7'd43) ch = ahex(qb >> ((3 - (cc - 7'd40)) * 4));
        if (screen == 4'd6 && cr == 5'd12 && cc >= 7'd35 && cc <= 7'd38) begin
            case (qop)
                2'd0: ch = str8(64'h414E442020202020, cc - 7'd35);
                2'd1: ch = str8(64'h4F52202020202020, cc - 7'd35);
                2'd2: ch = str8(64'h584F522020202020, cc - 7'd35);
                2'd3: ch = str8(64'h4144442020202020, cc - 7'd35);
            endcase
        end
        if (screen == 4'd6 && cr == 5'd14 && cc >= 7'd54 && cc <= 7'd57) ch = ahex(qans >> ((3 - (cc - 7'd54)) * 4));
        if (screen == 4'd6 && cr == 5'd15 && cc == 7'd45) ch = adig(qte);
        if (screen == 4'd6 && cr == 5'd15 && cc == 7'd46) ch = adig(qon);
    end
endmodule
