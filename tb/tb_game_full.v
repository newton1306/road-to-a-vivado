module tb_game_full;
    reg CLK = 0;
    reg CPU_RESETN = 1;
    reg BTNU = 0, BTND = 0, BTNL = 0, BTNR = 0, BTNC = 0;
    reg [15:0] SW = 16'd0;
    wire [3:0] VGA_R, VGA_G, VGA_B;
    wire VGA_HS, VGA_VS;
    wire [7:0] AN;
    wire CA, CB, CC, CD, CE, CF, CG, DP;
    wire [15:0] LED;
    integer guard;
    reg ok = 1;

    top dut (
        .CLK100MHZ(CLK), .CPU_RESETN(CPU_RESETN),
        .BTNU(BTNU), .BTND(BTND), .BTNL(BTNL), .BTNR(BTNR), .BTNC(BTNC),
        .SW(SW), .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B), .VGA_HS(VGA_HS), .VGA_VS(VGA_VS),
        .AN(AN), .CA(CA), .CB(CB), .CC(CC), .CD(CD), .CE(CE), .CF(CF), .CG(CG), .DP(DP), .LED(LED)
    );
    defparam dut.u_in.DEBOUNCE_CYCLES = 4;
    defparam dut.u_tick.TICK_CYCLES = 10;
    defparam dut.u_seg.DIV = 16;
    always #5 CLK = ~CLK;

    task step; begin @(posedge CLK); #1; end endtask

    task press_c; begin
        BTNC = 1'b1; repeat (60) @(posedge CLK); BTNC = 1'b0; repeat (12) @(posedge CLK);
    end endtask

    task wait_state; input [3:0] s; begin
        guard = 0;
        while (dut.u_gc.state !== s && guard < 900) begin step; guard = guard + 1; end
        if (guard >= 900) ok = 0;
    end endtask

    task wait_grade; input [2:0] g; begin
        guard = 0;
        while (dut.u_level.grade !== g && guard < 900) begin step; guard = guard + 1; end
        if (guard >= 900) ok = 0;
    end endtask

    task wait_quiz; begin
        guard = 0;
        while (!dut.u_quiz.active && guard < 900) begin step; guard = guard + 1; end
        if (guard >= 900) ok = 0;
    end endtask

    task reset_game; input [2:0] g; begin
        force dut.ghost_fits = 1'b1;
        force dut.ghost_mask = 64'h1;
        force dut.occupied = 64'd0;
        force dut.ice = 64'd0;
        SW = 16'd0; SW[14:12] = g;
        repeat (3) step;
        SW[15] = 1'b1; repeat (3) step; SW[15] = 1'b0;
        repeat (3) step;
        wait_state(4'd13);
        press_c;
        wait_state(4'd1);
    end endtask

    initial begin
        // 1. F -> D -> C -> B -> A -> WIN
        reset_game(3'd0);
        if (dut.u_level.grade !== 3'd0) ok = 0;
        force dut.u_score.score = 14'd150; wait_state(4'd1); SW[1:0] = 2'd0; press_c; wait_grade(3'd1);
        force dut.u_score.score = 14'd400; wait_state(4'd1); SW[1:0] = 2'd1; press_c; wait_grade(3'd2);
        force dut.u_score.score = 14'd750; wait_state(4'd1); SW[1:0] = 2'd2; press_c; wait_grade(3'd3);
        force dut.u_score.score = 14'd1200; wait_state(4'd1); SW[1:0] = 2'd0; press_c; wait_grade(3'd4);
        force dut.u_score.score = 14'd2000; wait_state(4'd1); SW[1:0] = 2'd1; press_c; wait_state(4'd15);
        release dut.u_score.score;
        if (dut.u_gc.state !== 4'd15) ok = 0;
        press_c; wait_state(4'd13);
        press_c; wait_state(4'd1);

        // 2. bomb explosion + correct quiz (+30)
        reset_game(3'd2);
        release dut.occupied;
        force dut.u_bomb.active = 1'b1;
        force dut.u_bomb.count = 4'd1;
        wait_state(4'd1); press_c;
        wait_quiz;
        SW[3:0] = dut.u_quiz.result;
        press_c;
        guard = 0;
        while (dut.u_quiz.active && guard < 300) begin step; guard = guard + 1; end
        if (dut.u_quiz.active) ok = 0;
        release dut.u_bomb.active;
        release dut.u_bomb.count;

        // 3. bomb explosion + wrong quiz -> demotion C -> D
        reset_game(3'd2);
        force dut.u_bomb.active = 1'b1;
        force dut.u_bomb.count = 4'd1;
        wait_state(4'd1); press_c;
        wait_quiz;
        SW[3:0] = dut.u_quiz.result + 4'd1;
        press_c;
        wait_grade(3'd1);
        if (dut.u_level.grade !== 3'd1) ok = 0;
        release dut.u_bomb.active;
        release dut.u_bomb.count;

        // 4. ice melt
        reset_game(3'd1);
        force dut.ice = 64'hff;
        force dut.ice_zero = 1'b1;
        guard = 0;
        while (!dut.u_gc.melt_en && guard < 300) begin step; guard = guard + 1; end
        if (!dut.u_gc.melt_en) ok = 0;
        release dut.ice;
        repeat (4) step;
        release dut.ice_zero;

        // 5. GAME OVER when no unused block fits
        reset_game(3'd0);
        wait_state(4'd1);
        force dut.ghost_fits = 1'b0;
        force dut.u_gc.state = 4'd10;
        force dut.u_gc.check_cnt = 8'd0;
        step; step;
        release dut.u_gc.state;
        release dut.u_gc.check_cnt;
        wait_state(4'd14);
        if (dut.u_gc.state !== 4'd14) ok = 0;
        release dut.ghost_fits;
        release dut.u_gc.slot_used;

        // 6. a used tray slot cannot be placed again (no duplicate placement)
        reset_game(3'd0);
        force dut.u_gc.slot_used = 3'b001;
        wait_state(4'd1);
        SW[1:0] = 2'd0;
        press_c;
        if (dut.u_gc.state !== 4'd1) ok = 0;
        if (dut.u_gc.place_en !== 1'b0) ok = 0;
        release dut.u_gc.slot_used;

        // 7. restart after GAME OVER: board clears, grade/score relatch
        reset_game(3'd0);
        release dut.occupied;
        release dut.ice;
        wait_state(4'd1);
        SW[1:0] = 2'd0;
        press_c;
        repeat (10) step;
        if (dut.occupied[0] !== 1'b1) ok = 0;
        force dut.ghost_fits = 1'b0;
        force dut.u_gc.state = 4'd10;
        force dut.u_gc.check_cnt = 8'd0;
        step; step;
        release dut.u_gc.state;
        release dut.u_gc.check_cnt;
        wait_state(4'd14);
        if (dut.occupied[0] !== 1'b1) ok = 0;
        press_c;
        if (dut.u_gc.state !== 4'd13) ok = 0;
        release dut.ghost_fits;
        SW[14:12] = 3'd2;
        repeat (4) step;
        press_c;
        wait_state(4'd1);
        if (dut.occupied !== 64'd0) ok = 0;
        if (dut.u_level.grade !== 3'd2) ok = 0;
        if (dut.u_score.score !== 14'd400) ok = 0;
        release dut.ghost_fits;
        release dut.ghost_mask;
        release dut.occupied;
        release dut.ice;

        if (ok) $display("PASS game_full");
        else $display("FAIL game_full: scenario check");
        $finish;
    end
endmodule
