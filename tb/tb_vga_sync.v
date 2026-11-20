module tb_vga_sync;
    reg clk = 0;
    reg rst_n = 0;
    wire hs, vs, video_on;
    wire [9:0] x, y;
    integer cyc, hs_low_start, hs_low_end, v_on_cnt;
    reg hs_prev;
    vga_sync dut(.clk(clk), .rst_n(rst_n), .hs(hs), .vs(vs), .video_on(video_on), .x(x), .y(y));
    always #5 clk = ~clk;
    initial begin
        cyc = 0; v_on_cnt = 0; hs_low_start = -1; hs_low_end = -1; hs_prev = 1;
        repeat (2) @(posedge clk);
        rst_n = 1;
        while (cyc < 800) begin
            @(posedge clk);
            cyc = cyc + 1;
            if (video_on) v_on_cnt = v_on_cnt + 1;
            if (!hs && hs_prev && hs_low_start < 0) hs_low_start = cyc;
            if (hs && !hs_prev && hs_low_start >= 0 && hs_low_end < 0) hs_low_end = cyc;
            hs_prev = hs;
        end
        if (hs_low_start != 657 || (hs_low_end - hs_low_start) != 96 || v_on_cnt != 640)
            $display("FAIL vga_sync: hs %d..%d len %d von %d", hs_low_start, hs_low_end, hs_low_end-hs_low_start, v_on_cnt);
        else
            $display("PASS vga_sync");
        $finish;
    end
endmodule
