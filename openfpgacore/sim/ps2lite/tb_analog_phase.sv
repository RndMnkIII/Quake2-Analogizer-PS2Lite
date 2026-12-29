// The real scanout module + analog_ce_lock, at both possible clock phases and
// several reset release points. The 240p raster must produce 15.75 kHz HSYNC
// and re-align to the LCD frame (VSYNC period = 525 * 780 LCD pixels).
`timescale 1ns/1ns
module tb_analog_phase;
    reg ca = 0, cv = 0, cv90 = 0, rn = 0;
    reg [9:0] x = 0, y = 0;
    reg line_start = 0;                        // as in core_top: registered x == 0
    always @(posedge cv) line_start <= (x == 0);
    integer PH, RST;
    always #10 ca = ~ca;                       // 49.152 MHz
    initial begin
        if (!$value$plusargs("PH=%d", PH)) PH = 0;
        #(11 + 20 * PH);
        forever begin cv = 1; #20; cv = 0; #20; end   // 24.576 MHz
    end
    always @(cv) cv90 <= #10 cv;
    always @(posedge cv) if (rn) begin
        if (x == 779) begin x <= 0; y <= (y == 524) ? 10'd0 : y + 10'd1; end
        else x <= x + 10'd1;
    end
    reg vid90_prev = 0;
    always @(posedge ca) vid90_prev <= cv90;
    reg [1:0] rsync = 0;
    always @(posedge ca) rsync <= {rsync[0], rn};

    wire ce, hs, vs;
    analog_ce_lock lock_i (.clk(ca), .reset_n_vid(rn), .reset_n_analog(rsync[1]),
                           .vid90_prev(vid90_prev), .line_start(line_start), .ce_pix(ce));
    video_CRT_scanout_indexed_BRAM dut (
        .clk_video(cv), .reset_n(rn), .x_count(x), .y_count(y), .line_start(line_start),
        .clk_analog(ca), .reset_analog_n(rsync[1]), .analog_ce_pix(ce),
        .analog_scanlines(2'd0), .analog_timing(2'd0), .analog_fetch_ena(1'b1),
        .analog_hsync(hs), .analog_vsync(vs), .out_width(10'd640), .out_height(10'd480),
        .fb_base_addr(25'd0), .color_mode(3'd0), .fb_width(10'd320), .fb_height(10'd240),
        .fb_stride(16'd320), .analog_fb_base_addr(25'd0), .analog_color_mode(3'd0),
        .analog_fb_width(10'd320), .analog_fb_height(10'd240), .analog_fb_stride(16'd320));

    integer nh = 0, nv = 0;
    time th = 0, tv = 0, hper = 0, vper = 0;
    always @(posedge hs) begin if (th != 0) hper = $time - th; th = $time; nh = nh + 1; end
    always @(posedge vs) begin if (tv != 0) vper = $time - tv; tv = $time; nv = nv + 1; end

    initial begin
        if (!$value$plusargs("RST=%d", RST)) RST = 0;
        #100;
        repeat (RST + 1) @(posedge cv);     // reset released in the video domain
        rn <= 1;
        #60000000;
        $display("PH=%0d RST=%0d hsync=%0d period=%0t vsync=%0d period=%0t", PH, RST, nh, hper, nv, vper);
        // 780 * 2 LCD pixels * 40 ns = 62.4 us; one LCD frame = 16.38 ms
        if (nh > 900 && hper == 62400 && nv >= 3 && vper == 16380000) $display("PHASE OK");
        else $display("PHASE FAIL");
        $finish;
    end
endmodule
