module tb_ps2_mouse;
    reg clk = 0;
    reg rst_n = 0;
    tri1 ps2_clk;
    tri1 ps2_data;
    reg dev_clk_low = 0;
    reg dev_data_low = 0;

    assign ps2_clk  = dev_clk_low  ? 1'b0 : 1'bz;
    assign ps2_data = dev_data_low ? 1'b0 : 1'bz;

    wire [9:0] mouse_x, mouse_y;
    wire btn_left, btn_right, left_press, left_release, right_press, mouse_active;

    ps2_mouse #(
        .INIT_WAIT(20),
        .INHIBIT_CYCLES(30),
        .RETRY_WAIT(50),
        .PKT_TIMEOUT(400)
    ) dut (
        .clk(clk), .rst_n(rst_n),
        .ps2_clk(ps2_clk), .ps2_data(ps2_data),
        .mouse_x(mouse_x), .mouse_y(mouse_y),
        .btn_left(btn_left), .btn_right(btn_right),
        .left_press(left_press), .left_release(left_release),
        .right_press(right_press), .mouse_active(mouse_active)
    );

    always #20 clk = ~clk; // 25 MHz (40ns period)

    reg fail = 0;
    reg [8:0] captured_tx = 9'd0;
    reg seen_lp = 0, seen_lr = 0, seen_rp = 0;

    always @(posedge clk) begin
        if (left_press)   seen_lp <= 1'b1;
        if (left_release) seen_lr <= 1'b1;
        if (right_press)  seen_rp <= 1'b1;
    end

    task recv_host_cmd;
        integer i;
        begin
            // Wait for host inhibit (clk pulled low) then release (clk=1, data=0)
            wait (ps2_clk === 1'b0);
            wait (ps2_clk === 1'b1 && ps2_data === 1'b0);
            repeat (15) @(posedge clk);
            for (i = 0; i < 9; i = i + 1) begin
                dev_clk_low = 1;
                repeat (16) @(posedge clk);
                dev_clk_low = 0;
                repeat (16) @(posedge clk);
                captured_tx[i] = ps2_data;
            end
            // 10th clock: stop bit
            dev_clk_low = 1;
            repeat (16) @(posedge clk);
            dev_clk_low = 0;
            repeat (16) @(posedge clk);
            // 11th clock: device pulls DATA low for ACK
            dev_data_low = 1;
            repeat (10) @(posedge clk);
            dev_clk_low = 1;
            repeat (16) @(posedge clk);
            dev_clk_low = 0;
            dev_data_low = 0;
            repeat (20) @(posedge clk);
        end
    endtask

    task dev_send_byte;
        input [7:0] data;
        reg parity;
        integer i;
        begin
            parity = ~(^data); // odd parity
            // Start bit (0)
            dev_data_low = 1;
            repeat (12) @(posedge clk);
            dev_clk_low = 1; repeat (16) @(posedge clk);
            dev_clk_low = 0; repeat (16) @(posedge clk);
            // 8 data bits LSB first
            for (i = 0; i < 8; i = i + 1) begin
                dev_data_low = ~data[i];
                repeat (4) @(posedge clk);
                dev_clk_low = 1; repeat (16) @(posedge clk);
                dev_clk_low = 0; repeat (16) @(posedge clk);
            end
            // Parity bit
            dev_data_low = ~parity;
            repeat (4) @(posedge clk);
            dev_clk_low = 1; repeat (16) @(posedge clk);
            dev_clk_low = 0; repeat (16) @(posedge clk);
            // Stop bit (1)
            dev_data_low = 0;
            repeat (4) @(posedge clk);
            dev_clk_low = 1; repeat (16) @(posedge clk);
            dev_clk_low = 0; repeat (16) @(posedge clk);
        end
    endtask

    task send_pkt;
        input [7:0] b0, b1, b2;
        begin
            dev_send_byte(b0);
            dev_send_byte(b1);
            dev_send_byte(b2);
            repeat (5) @(posedge clk);
        end
    endtask

    initial begin
        rst_n = 0;
        repeat (5) @(negedge clk);
        rst_n = 1;

        if (mouse_x !== 10'd320 || mouse_y !== 10'd240 || mouse_active !== 1'b0) fail = 1;

        // 1. Capture 0xF4 command and verify odd parity bit (0)
        recv_host_cmd();
        if (captured_tx !== {1'b0, 8'hF4}) begin
            $display("FAIL ps2_mouse: expected TX {0, F4}, got %b %h", captured_tx[8], captured_tx[7:0]);
            fail = 1;
        end

        // 2. Send ACK 0xFA
        dev_send_byte(8'hFA);
        repeat (10) @(posedge clk);

        // 3. Packet 1: left press, dx=+20, dy=+10 -> x=340, y=230
        seen_lp = 0; seen_lr = 0; seen_rp = 0;
        send_pkt(8'b0000_1001, 8'd20, 8'd10);
        if (!mouse_active || mouse_x !== 10'd340 || mouse_y !== 10'd230 || !btn_left || !seen_lp) begin
            $display("FAIL ps2_mouse: pkt1 x=%0d y=%0d l=%b act=%b", mouse_x, mouse_y, btn_left, mouse_active);
            fail = 1;
        end

        // 4. Packet 2: left release, dx=+50, dy=-20 (0xEC with sign=1) -> x=390, y=250
        seen_lr = 0;
        send_pkt(8'b0010_1000, 8'd50, 8'hEC);
        if (mouse_x !== 10'd390 || mouse_y !== 10'd250 || btn_left || !seen_lr) begin
            $display("FAIL ps2_mouse: pkt2 x=%0d y=%0d l=%b lr=%b", mouse_x, mouse_y, btn_left, seen_lr);
            fail = 1;
        end

        // 5. Packet 3: large negative X (-256 twice -> clamp 0), large positive Y (+255 -> y=0), right press
        seen_rp = 0;
        send_pkt(8'b0001_1010, 8'h00, 8'hFF); // dx=-256 (x=134), dy=+255 (y=-5 -> 0)
        if (mouse_x !== 10'd134 || mouse_y !== 10'd0 || !btn_right || !seen_rp) begin
            $display("FAIL ps2_mouse: pkt3 x=%0d y=%0d r=%b rp=%b", mouse_x, mouse_y, btn_right, seen_rp);
            fail = 1;
        end
        send_pkt(8'b0001_1010, 8'h00, 8'h00); // dx=-256 -> clamp 0
        if (mouse_x !== 10'd0) begin
            $display("FAIL ps2_mouse: clamp0 x=%0d", mouse_x);
            fail = 1;
        end

        // 6. Clamp max (639, 479)
        send_pkt(8'b0010_1000, 8'd255, 8'h00); // +255, -256 -> x=255, y=256
        send_pkt(8'b0010_1000, 8'd255, 8'h00); // +255, -256 -> x=510, y=479
        send_pkt(8'b0010_1000, 8'd200, 8'h00); // +200, -256 -> x=639, y=479
        if (mouse_x !== 10'd639 || mouse_y !== 10'd479) begin
            $display("FAIL ps2_mouse: clampmax x=%0d y=%0d", mouse_x, mouse_y);
            fail = 1;
        end

        if (!fail) $display("PASS ps2_mouse");
        $finish;
    end
endmodule
