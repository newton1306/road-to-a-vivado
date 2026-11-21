module tb_placement_check;
    reg [24:0] mask = 0;
    reg [2:0] cc = 0, rr = 0;
    reg [63:0] occ = 0;
    wire [63:0] placed;
    wire fits;
    reg fail = 0;
    placement_check dut(.shape_mask(mask), .cursor_col(cc), .cursor_row(rr), .occupied(occ), .placed_mask(placed), .fits(fits));
    initial begin
        mask = 25'h63; cc = 0; rr = 0; occ = 0; #1;
        if (!fits || placed !== 64'h0000000000000303) fail = 1;
        cc = 3'd7; rr = 3'd7; #1;
        if (fits) fail = 1;
        cc = 0; rr = 0; occ = 64'h1; #1;
        if (fits) fail = 1;
        if (fail) $display("FAIL placement_check"); else $display("PASS placement_check");
        $finish;
    end
endmodule
