module tb_top;
    reg CLK100MHZ = 0;
    reg BTNU = 0, BTND = 0, BTNL = 0, BTNR = 0, BTNC = 0;
    reg [15:0] SW = 16'd0;
    wire [3:0] VGA_R, VGA_G, VGA_B;
    wire VGA_HS, VGA_VS;
    wire [7:0] AN;
    wire CA, CB, CC, CD, CE, CF, CG, DP;
    wire [15:0] LED;
    integer i;
    reg saw_hs_low;
    top dut (
        .CLK100MHZ(CLK100MHZ), .BTNU(BTNU), .BTND(BTND), .BTNL(BTNL),
        .BTNR(BTNR), .BTNC(BTNC), .SW(SW),
        .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B),
        .VGA_HS(VGA_HS), .VGA_VS(VGA_VS),
        .AN(AN), .CA(CA), .CB(CB), .CC(CC), .CD(CD), .CE(CE),
        .CF(CF), .CG(CG), .DP(DP), .LED(LED)
    );
    defparam dut.u_in.DEBOUNCE_CYCLES = 4;
    defparam dut.u_tick.TICK_CYCLES = 10;
    always #5 CLK100MHZ = ~CLK100MHZ;
    initial begin
        SW = 16'd0; BTNU = 0; saw_hs_low = 0;
        repeat (4) @(posedge CLK100MHZ);
        SW[15] = 1'b1;
        repeat (2) @(posedge CLK100MHZ);
        SW[15] = 1'b0;
        SW[3:0] = 4'h5;
        SW[14:12] = 3'd3;
        BTNU = 1'b1;
        for (i = 0; i < 200; i = i + 1) @(posedge CLK100MHZ);
        BTNU = 1'b0;
        for (i = 0; i < 3300; i = i + 1) begin
            @(posedge CLK100MHZ);
            if (VGA_HS == 1'b0) saw_hs_low = 1'b1;
        end
        if (LED[3:0] !== 4'h5 || LED[7:5] !== 3'd3 || LED[8] !== 1'b1 || !saw_hs_low)
            $display("FAIL top: led=%b grade=%b btn=%b hs=%b", LED[3:0], LED[7:5], LED[8], saw_hs_low);
        else
            $display("PASS top");
        $finish;
    end
endmodule
