module ps2_mouse #(
    parameter INIT_WAIT      = 3750000, // ~150 ms at 25 MHz (override small in sim)
    parameter INHIBIT_CYCLES = 3000,    // ~120 us inhibit pulse
    parameter RETRY_WAIT     = 6250000, // ~250 ms retry if no mouse / ACK
    parameter PKT_TIMEOUT    = 250000   // ~10 ms mid-packet timeout resync
)(
    input  wire clk,
    input  wire rst_n,
    inout  wire ps2_clk,
    inout  wire ps2_data,
    output reg  [9:0] mouse_x,
    output reg  [9:0] mouse_y,
    output reg  btn_left,
    output reg  btn_right,
    output reg  left_press,
    output reg  left_release,
    output reg  right_press,
    output reg  mouse_active
);
    // Open-drain bidirectional control
    reg ps2_clk_oe;
    reg ps2_data_oe;
    assign ps2_clk  = ps2_clk_oe  ? 1'b0 : 1'bz;
    assign ps2_data = ps2_data_oe ? 1'b0 : 1'bz;

    // 2-FF sync + 8-bit majority/clean filter on PS2_CLK and PS2_DATA
    reg [1:0] c_sync, d_sync;
    reg [7:0] c_filt, d_filt;
    reg c_clean, d_clean, c_prev;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            c_sync  <= 2'b11; d_sync  <= 2'b11;
            c_filt  <= 8'hFF; d_filt  <= 8'hFF;
            c_clean <= 1'b1;  d_clean <= 1'b1;
            c_prev  <= 1'b1;
        end else begin
            c_sync <= {c_sync[0], ps2_clk};
            d_sync <= {d_sync[0], ps2_data};
            c_filt <= {c_filt[6:0], c_sync[1]};
            d_filt <= {d_filt[6:0], d_sync[1]};
            if (&c_filt)      c_clean <= 1'b1;
            else if (~|c_filt) c_clean <= 1'b0;
            if (&d_filt)      d_clean <= 1'b1;
            else if (~|d_filt) d_clean <= 1'b0;
            c_prev <= c_clean;
        end
    end

    wire clk_fall = c_prev && !c_clean;

    // FSM states
    localparam [2:0] ST_WAIT     = 3'd0,
                     ST_INHIBIT  = 3'd1,
                     ST_REQ_DATA = 3'd2,
                     ST_TX_BITS  = 3'd3,
                     ST_TX_ACK   = 3'd4,
                     ST_RX_ACK   = 3'd5,
                     ST_STREAM   = 3'd6;

    // Host TX command: 0xF4 (Enable Data Reporting), odd parity = 0 (5 ones in 0xF4)
    // Frame bits shifted out on clk_fall after Start(0): [0..7]=8'hF4, [8]=parity(0), [9]=stop(1)
    localparam [9:0] TX_FRAME = {1'b1, 1'b0, 8'hF4};

    reg [2:0]  st;
    reg [23:0] timer;
    reg [3:0]  bit_cnt;
    reg [10:0] rx_shift;
    reg [1:0]  pkt_idx;
    reg [7:0]  pkt_b0, pkt_b1;
    reg        rx_ready;
    reg [7:0]  rx_byte;

    // Signed 9-bit PS/2 movement intermediates (sign bit in byte 0 bits [4],[5])
    wire signed [10:0] dx_ext = {{2{pkt_b0[4]}}, pkt_b0[4], pkt_b1};
    wire signed [10:0] dy_ext = {{2{pkt_b0[5]}}, pkt_b0[5], rx_byte};
    wire signed [10:0] next_x = $signed({1'b0, mouse_x}) + dx_ext;
    wire signed [10:0] next_y = $signed({1'b0, mouse_y}) - dy_ext;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st           <= ST_WAIT;
            timer        <= INIT_WAIT[23:0];
            ps2_clk_oe   <= 1'b0;
            ps2_data_oe  <= 1'b0;
            bit_cnt      <= 4'd0;
            rx_shift     <= 11'd0;
            pkt_idx      <= 2'd0;
            pkt_b0       <= 8'd0;
            pkt_b1       <= 8'd0;
            rx_ready     <= 1'b0;
            rx_byte      <= 8'd0;
            mouse_x      <= 10'd320;
            mouse_y      <= 10'd240;
            btn_left     <= 1'b0;
            btn_right    <= 1'b0;
            left_press   <= 1'b0;
            left_release <= 1'b0;
            right_press  <= 1'b0;
            mouse_active <= 1'b0;
        end else begin
            rx_ready     <= 1'b0;
            left_press   <= 1'b0;
            left_release <= 1'b0;
            right_press  <= 1'b0;

            case (st)
                ST_WAIT: begin
                    ps2_clk_oe  <= 1'b0;
                    ps2_data_oe <= 1'b0;
                    if (timer == 24'd0) begin
                        ps2_clk_oe <= 1'b1; // inhibit clock
                        timer      <= INHIBIT_CYCLES[23:0];
                        st         <= ST_INHIBIT;
                    end else begin
                        timer <= timer - 24'd1;
                    end
                end

                ST_INHIBIT: begin
                    ps2_clk_oe <= 1'b1;
                    if (timer == 24'd0) begin
                        ps2_data_oe <= 1'b1; // Start bit = 0
                        timer       <= 24'd100;
                        st          <= ST_REQ_DATA;
                    end else begin
                        timer <= timer - 24'd1;
                    end
                end

                ST_REQ_DATA: begin
                    ps2_data_oe <= 1'b1;
                    if (timer == 24'd0) begin
                        ps2_clk_oe <= 1'b0; // release clock; device clocks TX
                        bit_cnt    <= 4'd0;
                        timer      <= PKT_TIMEOUT[23:0];
                        st         <= ST_TX_BITS;
                    end else begin
                        timer <= timer - 24'd1;
                    end
                end

                ST_TX_BITS: begin
                    if (clk_fall) begin
                        timer <= PKT_TIMEOUT[23:0];
                        if (bit_cnt < 4'd9) begin
                            // Bits 0..8: data[0..7] + parity
                            ps2_data_oe <= ~TX_FRAME[bit_cnt];
                            bit_cnt     <= bit_cnt + 4'd1;
                        end else begin
                            // Release data for Stop bit (1) and wait for device ACK
                            ps2_data_oe <= 1'b0;
                            st          <= ST_TX_ACK;
                        end
                    end else if (timer == 24'd0) begin
                        // No mouse connected or unresponsive -> wait and retry
                        ps2_clk_oe  <= 1'b0;
                        ps2_data_oe <= 1'b0;
                        timer       <= RETRY_WAIT[23:0];
                        st          <= ST_WAIT;
                    end else begin
                        timer <= timer - 24'd1;
                    end
                end

                ST_TX_ACK: begin
                    ps2_data_oe <= 1'b0;
                    if (clk_fall) begin
                        // Sample device ACK (0)
                        bit_cnt <= 4'd0;
                        timer   <= PKT_TIMEOUT[23:0];
                        st      <= ST_RX_ACK;
                    end else if (timer == 24'd0) begin
                        timer <= RETRY_WAIT[23:0];
                        st    <= ST_WAIT;
                    end else begin
                        timer <= timer - 24'd1;
                    end
                end

                ST_RX_ACK: begin
                    // Receive 0xFA ACK byte from mouse
                    if (clk_fall) begin
                        timer    <= PKT_TIMEOUT[23:0];
                        rx_shift <= {d_clean, rx_shift[10:1]};
                        if (bit_cnt == 4'd10) begin
                            bit_cnt <= 4'd0;
                            if (d_clean == 1'b1 && rx_shift[9:2] == 8'hFA) begin
                                pkt_idx <= 2'd0;
                                st      <= ST_STREAM;
                            end else if (rx_shift[9:2] == 8'hAA || rx_shift[9:2] == 8'h00) begin
                                // Mouse just finished BAT; re-send 0xF4 after short wait
                                timer <= INHIBIT_CYCLES[23:0];
                                st    <= ST_WAIT;
                            end else begin
                                timer <= RETRY_WAIT[23:0];
                                st    <= ST_WAIT;
                            end
                        end else begin
                            bit_cnt <= bit_cnt + 4'd1;
                        end
                    end else if (timer == 24'd0) begin
                        timer <= RETRY_WAIT[23:0];
                        st    <= ST_WAIT;
                    end else begin
                        timer <= timer - 24'd1;
                    end
                end

                ST_STREAM: begin
                    ps2_clk_oe  <= 1'b0;
                    ps2_data_oe <= 1'b0;
                    if (clk_fall) begin
                        timer    <= PKT_TIMEOUT[23:0];
                        rx_shift <= {d_clean, rx_shift[10:1]};
                        if (bit_cnt == 4'd10) begin
                            bit_cnt <= 4'd0;
                            // Check start(0) and stop(1) and odd parity
                            if (rx_shift[1] == 1'b0 && d_clean == 1'b1 && (^rx_shift[10:2] == 1'b1)) begin
                                rx_ready <= 1'b1;
                                rx_byte  <= rx_shift[9:2];
                            end
                        end else begin
                            bit_cnt <= bit_cnt + 4'd1;
                        end
                    end else if (pkt_idx != 2'd0) begin
                        if (timer == 24'd0) pkt_idx <= 2'd0;
                        else timer <= timer - 24'd1;
                    end

                    if (rx_ready) begin
                        case (pkt_idx)
                            2'd0: begin
                                if (rx_byte[3] == 1'b1) begin
                                    pkt_b0  <= rx_byte;
                                    pkt_idx <= 2'd1;
                                end
                            end
                            2'd1: begin
                                pkt_b1  <= rx_byte;
                                pkt_idx <= 2'd2;
                            end
                            2'd2: begin
                                pkt_idx      <= 2'd0;
                                mouse_active <= 1'b1;

                                // Update clamped screen coordinates
                                if (!pkt_b0[6]) begin
                                    if (next_x < 11'sd0)        mouse_x <= 10'd0;
                                    else if (next_x > 11'sd639) mouse_x <= 10'd639;
                                    else                        mouse_x <= next_x[9:0];
                                end
                                if (!pkt_b0[7]) begin
                                    if (next_y < 11'sd0)        mouse_y <= 10'd0;
                                    else if (next_y > 11'sd479) mouse_y <= 10'd479;
                                    else                        mouse_y <= next_y[9:0];
                                end

                                // Button state & edges
                                btn_left     <= pkt_b0[0];
                                btn_right    <= pkt_b0[1];
                                left_press   <= !btn_left && pkt_b0[0];
                                left_release <= btn_left && !pkt_b0[0];
                                right_press  <= !btn_right && pkt_b0[1];
                            end
                            default: pkt_idx <= 2'd0;
                        endcase
                    end
                end

                default: st <= ST_WAIT;
            endcase
        end
    end
endmodule
