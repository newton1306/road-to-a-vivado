module clk_gen (
    input  wire clk_in,
    input  wire rst_n,
    output wire clk_out,
    output wire locked
);
    reg [1:0] div;
    always @(posedge clk_in or negedge rst_n) begin
        if (!rst_n) div <= 2'd0;
        else div <= div + 2'd1;
    end
    assign clk_out = div[1];
    assign locked  = 1'b1;
endmodule
