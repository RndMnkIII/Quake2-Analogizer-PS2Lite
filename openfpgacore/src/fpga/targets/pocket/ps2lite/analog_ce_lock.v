//------------------------------------------------------------------------------
// analog_ce_lock.v - 12.288 MHz analog pixel enable, phase-locked to the LCD.
//
// The scanout shares one read slot between the LCD (every other clk cycle) and
// the analog raster (the cycle after ce_pix). A free-running divider can put
// every analog read on top of an LCD read: the analog raster then never
// advances and there is no sync at all. Same scheme as upstream's
// POCKET_LCD_PHASE, kept in its own module so it can be simulated.
// Author: RndMnkIII
//------------------------------------------------------------------------------
`default_nettype none

module analog_ce_lock (
    input  wire clk,            // 49.152 MHz
    input  wire reset_n_vid,    // video (24.576 MHz) domain reset
    input  wire reset_n_analog, // clk domain reset
    input  wire vid90_prev,     // clk_vid_90deg sampled on the previous clk edge
    input  wire line_start,     // one LCD pixel per line (video domain)
    output wire ce_pix
);
    // Low at the mid-pixel edge, high at the edge coincident with clk_vid.
    // Sample reset between video edges to avoid a hold path.
    reg run_mid = 1'b0, run = 1'b0;
    always @(negedge clk) run_mid <= reset_n_vid;
    always @(posedge clk) run     <= run_mid;
    wire lcd_mid = run && !vid90_prev;

    // Every other LCD pixel, always including the line_start one: the raster
    // uses it to re-align to the LCD frame. A line is an even number of LCD
    // pixels, so the cadence is unchanged after the first line. One extra enable on the first clock out of reset
    // primes the analog row walker.
    reg started = 1'b0, odd = 1'b0;
    always @(posedge clk) started <= reset_n_analog;
    always @(posedge clk)
        if (!run)         odd <= 1'b0;
        else if (lcd_mid) odd <= line_start ? 1'b1 : ~odd;

    assign ce_pix = !started || (lcd_mid && (line_start || !odd));
endmodule
`default_nettype wire
