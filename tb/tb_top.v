module tb_top;
    reg CLK100MHZ = 0;
    reg CPU_RESETN = 1;
    reg BTNU = 0, BTND = 0, BTNL = 0, BTNR = 0, BTNC = 0;
    reg [15:0] SW = 16'd0;
    wire [3:0] VGA_R, VGA_G, VGA_B;
    wire VGA_HS, VGA_VS;
    wire [7:0] AN;
    wire CA, CB, CC, CD, CE, CF, CG, DP;
    wire [15:0] LED;
    integer i, guard;
    reg saw_hs_low;
    reg fail = 0;
    top dut (
        .CLK100MHZ(CLK100MHZ), .CPU_RESETN(CPU_RESETN),
        .BTNU(BTNU), .BTND(BTND), .BTNL(BTNL),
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
        SW[14:12] = 3'd3;
        repeat (4) @(posedge CLK100MHZ);
        SW[15] = 1'b1;
        repeat (4) @(posedge CLK100MHZ);
        SW[15] = 1'b0;
        repeat (8) @(posedge CLK100MHZ);
        if (dut.u_gc.state !== 4'd13) fail = 1;

        BTNC = 1'b1;
        for (i = 0; i < 400; i = i + 1) @(posedge CLK100MHZ);
        BTNC = 1'b0;
        guard = 0;
        while (dut.u_gc.state !== 4'd1 && guard < 400) begin
            @(posedge CLK100MHZ); guard = guard + 1;
        end
        if (dut.u_gc.state !== 4'd1) fail = 1;

        SW[3:0] = 4'h5;
        BTNU = 1'b1;
        for (i = 0; i < 400; i = i + 1) @(posedge CLK100MHZ);
        BTNU = 1'b0;
        for (i = 0; i < 3300; i = i + 1) begin
            @(posedge CLK100MHZ);
            if (VGA_HS == 1'b0) saw_hs_low = 1'b1;
        end
        if (LED[4:0] !== 5'h0f || LED[8] !== 1'b1 || !saw_hs_low)
            $display("FAIL top: grade_led=%b btn=%b hs=%b", LED[4:0], LED[8], saw_hs_low);
        else if (fail) begin
            $display("FAIL top: state flow");
        end else begin
            CPU_RESETN = 1'b0;
            repeat (4) @(posedge CLK100MHZ);
            CPU_RESETN = 1'b1;
            repeat (4) @(posedge CLK100MHZ);
            if (dut.u_gc.state !== 4'd13 || LED[4:0] !== 5'h0f || LED[8] !== 1'b0)
                $display("FAIL top: cpu_resetn state=%d led=%b", dut.u_gc.state, LED[4:0]);
            else
                $display("PASS top");
        end
        $finish;
    end
endmodule
