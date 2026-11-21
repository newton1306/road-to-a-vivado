module board_reg (
    input  wire clk,
    input  wire rst_n,
    input  wire place_en,
    input  wire [63:0] place_mask,
    input  wire [2:0] place_color,
    input  wire clear_en,
    input  wire [63:0] clear_mask,
    input  wire melt_en,
    input  wire ice_set_en,
    input  wire [63:0] ice_mask,
    input  wire explode_en,
    input  wire [2:0] explode_row,
    input  wire [2:0] explode_col,
    input  wire rotate_en,
    output reg  [63:0] occupied,
    output reg  [191:0] color,
    output reg  [63:0] ice
);
    integer i, r, c;
    reg [63:0] exp_mask;
    reg [63:0] new_occ, new_ice;
    reg [191:0] new_color;

    always @(*) begin
        exp_mask = 64'd0;
        for (r = 0; r < 8; r = r + 1) exp_mask[r * 8 + explode_col] = 1'b1;
        for (c = 0; c < 8; c = c + 1) exp_mask[explode_row * 8 + c] = 1'b1;
    end

    always @(*) begin
        new_occ = occupied;
        new_ice = ice;
        new_color = color;
        if (place_en) begin
            new_occ = occupied | place_mask;
            for (i = 0; i < 64; i = i + 1)
                if (place_mask[i]) new_color[i * 3 +: 3] = place_color;
        end
        if (clear_en) begin
            new_occ = new_occ & ~clear_mask;
            new_ice = new_ice & ~clear_mask;
            for (i = 0; i < 64; i = i + 1)
                if (clear_mask[i]) new_color[i * 3 +: 3] = 3'd0;
        end
        if (explode_en) begin
            new_occ = new_occ & ~exp_mask;
            new_ice = new_ice & ~exp_mask;
            for (i = 0; i < 64; i = i + 1)
                if (exp_mask[i]) new_color[i * 3 +: 3] = 3'd0;
        end
        if (rotate_en) begin
            new_occ = 64'd0;
            new_ice = 64'd0;
            for (r = 0; r < 8; r = r + 1) begin
                for (c = 0; c < 8; c = c + 1) begin
                    new_occ[r * 8 + c] = occupied[(7 - c) * 8 + r];
                    new_ice[r * 8 + c] = ice[(7 - c) * 8 + r];
                    new_color[(r * 8 + c) * 3 +: 3] = color[((7 - c) * 8 + r) * 3 +: 3];
                end
            end
        end
        if (melt_en) new_ice = 64'd0;
        if (ice_set_en) new_ice = new_ice | ice_mask;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            occupied <= 64'd0;
            color <= 192'd0;
            ice <= 64'd0;
        end else begin
            occupied <= new_occ;
            color <= new_color;
            ice <= new_ice;
        end
    end
endmodule
