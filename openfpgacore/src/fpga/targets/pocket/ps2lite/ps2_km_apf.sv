//------------------------------------------------------------------------------
// ps2_km_apf.sv - Analogizer PS/2 Lite: PS/2 keyboard + mouse presented as the
// APF dock keyboard (cont3) and mouse (cont4), so openfpgaOS needs no new driver.
//
//   KCLK = pin30, KDAT = bank0[7]   (keyboard, listen only)
//   MCLK = pin31, MDAT = bank0[5]   (mouse, see ps2_mouse.sv)
//
// Author: RndMnkIII
//------------------------------------------------------------------------------
`default_nettype none
`timescale 1ns/1ps

module ps2_km_apf #(
    parameter integer CLK_HZ       = 74_250_000,
    parameter integer REPORT_TICKS = CLK_HZ / 250,   // at most one mouse report per 4 ms
    parameter integer REPLY_TICKS  = CLK_HZ
)(
    input  wire        clk,
    input  wire        en,

    input  wire        kclk_i,
    input  wire        kdat_i,
    input  wire        mclk_i,
    input  wire        mdat_i,
    output wire        mclk_oe,     // 1 = pull low
    output wire        mdat_oe,     // 1 = drive bank0 low

    output wire [31:0] kbd_key,
    output wire [31:0] kbd_joy,
    output wire [15:0] kbd_trig,
    output wire [31:0] mouse_key,
    output wire [31:0] mouse_joy,
    output wire [15:0] mouse_trig
);
    //------------------------------------------------------------- keyboard RX
    wire mouse_busy;
    reg [1:0]  kc_s = 2'b11, kd_s = 2'b11;
    reg        kc_f = 1'b1, kc_d = 1'b1;
    reg [9:0]  filt = 10'd0;
    localparam integer FILTER = CLK_HZ / 200_000;    // 5 us
    localparam integer FRAME  = CLK_HZ / 2_000;      // 500 us without edges
    reg [3:0]  n = 4'd0;
    reg [8:0]  sr;
    reg [16:0] wd = 17'd0;
    reg        code_new = 1'b0;
    reg [7:0]  code;

    always @(posedge clk) begin
        kc_s <= {kc_s[0], kclk_i};
        kd_s <= {kd_s[0], kdat_i};
        if (kc_s[1] == kc_f)            filt <= 10'd0;
        else if (filt >= FILTER[9:0]) begin kc_f <= kc_s[1]; filt <= 10'd0; end
        else                            filt <= filt + 10'd1;
        kc_d <= kc_f;

        code_new <= 1'b0;
        // bank0 is one direction group: ignore KDAT while the mouse host drives it
        if (!en || mouse_busy) begin
            n <= 4'd0;
        end else if (kc_d & ~kc_f) begin
            wd <= 17'd0;
            if (n == 4'd0) begin
                if (!kd_s[1]) n <= 4'd1;                       // start
            end else if (n <= 4'd9) begin
                sr <= {kd_s[1], sr[8:1]};                      // LSB first + parity
                n  <= n + 4'd1;
            end else begin
                if (kd_s[1] && ^sr) begin code <= sr[7:0]; code_new <= 1'b1; end
                n <= 4'd0;
            end
        end else if (n != 4'd0) begin
            wd <= wd + 17'd1;
            if (wd >= FRAME[16:0]) n <= 4'd0;
        end
    end

    //------------------------------------------------------------- set 2 -> HID
    // GENERATED from the PS/2 set 2 -> USB HID table
    function [7:0] hid_of(input [8:0] c);
        case (c)
            9'h001: hid_of = 8'h42;
            9'h003: hid_of = 8'h3E;
            9'h004: hid_of = 8'h3C;
            9'h005: hid_of = 8'h3A;
            9'h006: hid_of = 8'h3B;
            9'h007: hid_of = 8'h45;
            9'h009: hid_of = 8'h43;
            9'h00A: hid_of = 8'h41;
            9'h00B: hid_of = 8'h3F;
            9'h00C: hid_of = 8'h3D;
            9'h00D: hid_of = 8'h2B;
            9'h00E: hid_of = 8'h35;
            9'h015: hid_of = 8'h14;
            9'h016: hid_of = 8'h1E;
            9'h01A: hid_of = 8'h1D;
            9'h01B: hid_of = 8'h16;
            9'h01C: hid_of = 8'h04;
            9'h01D: hid_of = 8'h1A;
            9'h01E: hid_of = 8'h1F;
            9'h021: hid_of = 8'h06;
            9'h022: hid_of = 8'h1B;
            9'h023: hid_of = 8'h07;
            9'h024: hid_of = 8'h08;
            9'h025: hid_of = 8'h21;
            9'h026: hid_of = 8'h20;
            9'h029: hid_of = 8'h2C;
            9'h02A: hid_of = 8'h19;
            9'h02B: hid_of = 8'h09;
            9'h02C: hid_of = 8'h17;
            9'h02D: hid_of = 8'h15;
            9'h02E: hid_of = 8'h22;
            9'h031: hid_of = 8'h11;
            9'h032: hid_of = 8'h05;
            9'h033: hid_of = 8'h0B;
            9'h034: hid_of = 8'h0A;
            9'h035: hid_of = 8'h1C;
            9'h036: hid_of = 8'h23;
            9'h03A: hid_of = 8'h10;
            9'h03B: hid_of = 8'h0D;
            9'h03C: hid_of = 8'h18;
            9'h03D: hid_of = 8'h24;
            9'h03E: hid_of = 8'h25;
            9'h041: hid_of = 8'h36;
            9'h042: hid_of = 8'h0E;
            9'h043: hid_of = 8'h0C;
            9'h044: hid_of = 8'h12;
            9'h045: hid_of = 8'h27;
            9'h046: hid_of = 8'h26;
            9'h049: hid_of = 8'h37;
            9'h04A: hid_of = 8'h38;
            9'h04B: hid_of = 8'h0F;
            9'h04C: hid_of = 8'h33;
            9'h04D: hid_of = 8'h13;
            9'h04E: hid_of = 8'h2D;
            9'h052: hid_of = 8'h34;
            9'h054: hid_of = 8'h2F;
            9'h055: hid_of = 8'h2E;
            9'h058: hid_of = 8'h39;
            9'h05A: hid_of = 8'h28;
            9'h05B: hid_of = 8'h30;
            9'h05D: hid_of = 8'h31;
            9'h061: hid_of = 8'h64;
            9'h066: hid_of = 8'h2A;
            9'h069: hid_of = 8'h59;
            9'h06B: hid_of = 8'h5C;
            9'h06C: hid_of = 8'h5F;
            9'h070: hid_of = 8'h62;
            9'h071: hid_of = 8'h63;
            9'h072: hid_of = 8'h5A;
            9'h073: hid_of = 8'h5D;
            9'h074: hid_of = 8'h5E;
            9'h075: hid_of = 8'h60;
            9'h076: hid_of = 8'h29;
            9'h077: hid_of = 8'h53;
            9'h078: hid_of = 8'h44;
            9'h079: hid_of = 8'h57;
            9'h07A: hid_of = 8'h5B;
            9'h07B: hid_of = 8'h56;
            9'h07C: hid_of = 8'h55;
            9'h07D: hid_of = 8'h61;
            9'h07E: hid_of = 8'h47;
            9'h083: hid_of = 8'h40;
            9'h14A: hid_of = 8'h54;
            9'h15A: hid_of = 8'h58;
            9'h169: hid_of = 8'h4D;
            9'h16B: hid_of = 8'h50;
            9'h16C: hid_of = 8'h4A;
            9'h170: hid_of = 8'h49;
            9'h171: hid_of = 8'h4C;
            9'h172: hid_of = 8'h51;
            9'h174: hid_of = 8'h4F;
            9'h175: hid_of = 8'h52;
            9'h17A: hid_of = 8'h4E;
            9'h17D: hid_of = 8'h4B;
            default: hid_of = 8'h00;
        endcase
    endfunction

    reg        ext = 1'b0, brk = 1'b0;
    reg [2:0]  skip = 3'd0;
    reg        kbd_seen = 1'b0;
    reg [7:0]  mods = 8'd0;
    reg [7:0]  k [0:5];
    initial begin k[0]=0; k[1]=0; k[2]=0; k[3]=0; k[4]=0; k[5]=0; end

    // modifier bit (HID order: LCtrl LShift LAlt LGui RCtrl RShift RAlt RGui)
    function [7:0] mod_of(input [8:0] c);
        case (c)
            9'h014: mod_of = 8'h01;
            9'h012: mod_of = 8'h02;
            9'h011: mod_of = 8'h04;
            9'h11F: mod_of = 8'h08;
            9'h114: mod_of = 8'h10;
            9'h059: mod_of = 8'h20;
            9'h111: mod_of = 8'h40;
            9'h127: mod_of = 8'h80;
            default: mod_of = 8'h00;
        endcase
    endfunction

    wire [7:0] usage = hid_of({ext, code});
    wire [7:0] mbit  = mod_of({ext, code});
    wire [5:0] hit, free;
    genvar g;
    generate for (g = 0; g < 6; g = g + 1) begin : g_slot
        assign hit[g]  = (k[g] == usage);
        assign free[g] = (k[g] == 8'h00);
    end endgenerate
    wire [5:0] first_free = free & (~free + 6'd1);

    integer i;
    always @(posedge clk) begin
        if (!en) begin
            ext <= 1'b0; brk <= 1'b0; skip <= 3'd0; kbd_seen <= 1'b0; mods <= 8'd0;
            for (i = 0; i < 6; i = i + 1) k[i] <= 8'd0;
        end else if (code_new) begin
            kbd_seen <= 1'b1;
            if (skip != 3'd0)      skip <= skip - 3'd1;
            else if (code == 8'hE1) skip <= 3'd7;              // Pause: ignored
            else if (code == 8'hE0) ext <= 1'b1;
            else if (code == 8'hF0) brk <= 1'b1;
            else begin
                ext <= 1'b0;
                brk <= 1'b0;
                if (code == 8'hAA && !brk) begin               // (re)plugged: release all
                    mods <= 8'd0;
                    for (i = 0; i < 6; i = i + 1) k[i] <= 8'd0;
                end else if (mbit != 8'h00) begin
                    mods <= brk ? (mods & ~mbit) : (mods | mbit);
                end else if (usage != 8'h00) begin
                    for (i = 0; i < 6; i = i + 1) begin
                        if (brk && hit[i])                        k[i] <= 8'd0;
                        else if (!brk && hit == 6'd0 && first_free[i]) k[i] <= usage;
                    end
                end
            end
        end
    end

    assign kbd_key  = kbd_seen ? {4'h4, 20'd0, mods} : 32'd0;
    assign kbd_joy  = {k[0], k[1], k[2], k[3]};
    assign kbd_trig = {k[4], k[5]};

    //------------------------------------------------------------- mouse
    wire              ready, valid;
    wire [2:0]        btn;
    wire signed [8:0] dx, dy;

    ps2_mouse #(.CLK_HZ(CLK_HZ), .ENABLE_WHEEL(1'b0), .REPLY_TICKS(REPLY_TICKS)) mouse (
        .clk(clk), .rst(~en),
        .ps2_clk_i(mclk_i), .ps2_dat_i(mdat_i),
        .ps2_clk_oe(mclk_oe), .ps2_dat_oe(mdat_oe), .tx_busy(mouse_busy),
        .init_done(ready), .has_wheel(), .mouse_valid(valid),
        .btn(btn), .dx(dx), .dy(dy), .dz());

    function signed [11:0] sat(input signed [12:0] v);
        sat = (v > 13'sd2047) ? 12'sd2047 : (v < -13'sd2047) ? -12'sd2047 : v[11:0];
    endfunction
    function signed [7:0] clip8(input signed [11:0] v);
        clip8 = (v > 12'sd127) ? 8'sd127 : (v < -12'sd127) ? -8'sd127 : v[7:0];
    endfunction

    reg signed [11:0] ax = 12'sd0, ay = 12'sd0;
    reg [2:0]         btn_now = 3'd0, btn_sent = 3'd0;
    reg [15:0]        count = 16'd0;
    reg [7:0]         rx = 8'd0, ry = 8'd0;
    reg [26:0]        t = 27'd0;

    wire due = (t >= REPORT_TICKS[26:0] - 27'd1);
    wire send = due && ((ax != 0) || (ay != 0) || (btn_now != btn_sent));
    wire signed [7:0] sx = clip8(ax), sy = clip8(ay);
    // HID counts Y downwards, PS/2 upwards
    wire signed [12:0] nx = $signed(ax) - (send ? $signed(sx) : 8'sd0) + (valid ? $signed(dx) : 9'sd0);
    wire signed [12:0] ny = $signed(ay) - (send ? $signed(sy) : 8'sd0) - (valid ? $signed(dy) : 9'sd0);

    always @(posedge clk) begin
        if (!en || !ready) begin
            ax <= 12'sd0; ay <= 12'sd0; btn_now <= 3'd0; btn_sent <= 3'd0;
            rx <= 8'd0; ry <= 8'd0; t <= 27'd0;
        end else begin
            t  <= due ? (send ? 27'd0 : t) : t + 27'd1;
            ax <= sat(nx);
            ay <= sat(ny);
            if (valid) btn_now <= btn;
            if (send) begin
                rx <= sx; ry <= sy; btn_sent <= btn_now; count <= count + 16'd1;
            end
        end
    end

    assign mouse_key  = ready ? {4'h5, 12'd0, count} : 32'd0;
    assign mouse_joy  = {13'd0, btn_sent, 8'd0, rx};
    assign mouse_trig = {8'd0, ry};
endmodule
`default_nettype wire
