module top (
    input  wire CLK100MHZ,
    input  wire BTNU,
    input  wire BTND,
    input  wire BTNL,
    input  wire BTNR,
    input  wire BTNC,
    input  wire [15:0] SW,
    output wire [3:0] VGA_R,
    output wire [3:0] VGA_G,
    output wire [3:0] VGA_B,
    output wire VGA_HS,
    output wire VGA_VS,
    output reg  [7:0] AN,
    output reg  CA, CB, CC, CD, CE, CF, CG, DP,
    output wire [15:0] LED
);
    wire clk;
    wire locked;
    wire rst_n = ~SW[15];

    clk_gen u_clk (.clk_in(CLK100MHZ), .rst_n(rst_n), .clk_out(clk), .locked(locked));

    wire [4:0] pulse;
    input_conditioner #(.DEBOUNCE_CYCLES(250000)) u_in (
        .clk(clk), .rst_n(rst_n),
        .btn({BTNC, BTNR, BTND, BTNL, BTNU}),
        .pulse(pulse)
    );

    wire tick;
    tick_gen #(.TICK_CYCLES(25000000)) u_tick (.clk(clk), .rst_n(rst_n), .tick(tick));

    wire hs, vs, video_on;
    wire [9:0] x, y;
    vga_sync u_vga (.clk(clk), .rst_n(rst_n), .hs(hs), .vs(vs), .video_on(video_on), .x(x), .y(y));

    reg [4:0] btn_latch;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) btn_latch <= 5'd0;
        else btn_latch <= btn_latch | pulse;
    end

    assign LED[3:0]   = SW[3:0];
    assign LED[7:5]   = SW[14:12];
    assign LED[12:8]  = btn_latch;
    assign LED[13]    = video_on;
    assign LED[14]    = tick;
    assign LED[15]    = ~locked;

    wire inb = (x[9:5] >= 6 && x[9:5] < 14 && y[9:5] >= 2 && y[9:5] < 10);
    wire [2:0] cc = x[9:5] - 6'd6;
    wire [2:0] rr = y[9:5] - 6'd2;
    wire [1:0] pat = (rr + cc + SW[1:0]) & 2'd3;

    reg [11:0] rgb;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) rgb <= 12'd0;
        else if (!video_on) rgb <= 12'd0;
        else if (y[9:5] == 0 || y[9:5] == 1) rgb <= 12'h0f0;
        else if (inb) begin
            case (pat)
                2'd0: rgb <= 12'he00;
                2'd1: rgb <= 12'h0e0;
                2'd2: rgb <= 12'h00e;
                2'd3: rgb <= 12'hee0;
            endcase
        end else rgb <= 12'h222;
    end
    assign VGA_R = rgb[11:8];
    assign VGA_G = rgb[7:4];
    assign VGA_B = rgb[3:0];
    assign VGA_HS = hs;
    assign VGA_VS = vs;

    reg [15:0] scan;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) scan <= 16'd0;
        else scan <= scan + 16'd1;
    end
    reg [6:0] seg;
    always @(*) begin
        case (SW[3:0])
            4'h0: seg = 7'b0000001;
            4'h1: seg = 7'b1001111;
            4'h2: seg = 7'b0010010;
            4'h3: seg = 7'b0000110;
            4'h4: seg = 7'b1001100;
            4'h5: seg = 7'b0100100;
            4'h6: seg = 7'b0100000;
            4'h7: seg = 7'b0001111;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0000100;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b1100000;
            4'hC: seg = 7'b0110001;
            4'hD: seg = 7'b1000010;
            4'hE: seg = 7'b0110000;
            4'hF: seg = 7'b0111000;
        endcase
    end
    always @(*) begin
        AN = 8'hff;
        AN[scan[2:0]] = 1'b0;
        {CA,CB,CC,CD,CE,CF,CG} = seg;
        DP = 1'b1;
    end
endmodule
