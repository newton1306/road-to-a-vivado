module freeze_ctrl (
    input  wire clk,
    input  wire rst_n,
    input  wire trigger,
    input  wire [63:0] occupied,
    input  wire [15:0] rand,
    output reg  [63:0] ice_mask,
    output reg  valid
);
    integer start, k, idx, found;
    reg [63:0] pick;
    always @(*) begin
        ice_mask = 64'd0;
        pick = 64'd0;
        found = 0;
        start = rand[5:0];
        for (k = 0; k < 64; k = k + 1) begin
            if (found < 3) begin
                idx = (start + k) & 6'd63;
                if (occupied[idx]) begin
                    pick[idx] = 1'b1;
                    found = found + 1;
                end
            end
        end
        ice_mask = pick;
        valid = (found == 3) && trigger;
    end
endmodule
