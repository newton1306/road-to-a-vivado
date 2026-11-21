module bomb_ctrl (
    input  wire clk,
    input  wire rst_n,
    input  wire trigger,
    input  wire finish,
    input  wire [63:0] occupied,
    input  wire [15:0] rand,
    input  wire move_pulse,
    input  wire [63:0] clear_mask,
    input  wire clear_valid,
    output reg  active,
    output reg  [5:0] pos,
    output reg  [3:0] count,
    output wire defused,
    output wire exploded
);
    integer k;
    reg [5:0] newpos;
    reg exp_r;
    reg found;
    always @(*) begin
        newpos = rand[5:0];
        found = 1'b0;
        for (k = 0; k < 64; k = k + 1) begin
            if (!found && !occupied[(rand[5:0] + k[5:0]) & 6'd63]) begin
                newpos = (rand[5:0] + k[5:0]) & 6'd63;
                found = 1'b1;
            end
        end
    end
    assign defused = active && clear_valid && clear_mask[pos];
    assign exploded = exp_r;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            active <= 1'b0;
            count <= 4'd0;
            pos <= 6'd0;
            exp_r <= 1'b0;
        end else begin
            exp_r <= 1'b0;
            if (trigger && !active) begin
                active <= 1'b1;
                count <= 4'd8;
                pos <= newpos;
            end else if (active && defused) begin
                active <= 1'b0;
            end else if (active && move_pulse) begin
                if (count <= 4'd1) begin
                    count <= 4'd0;
                    active <= 1'b0;
                    exp_r <= 1'b1;
                end else begin
                    count <= count - 4'd1;
                end
            end else if (finish) begin
                active <= 1'b0;
            end
        end
    end
endmodule
