//------------------------------------------------------------------------------
// analog_csync.v - composite sync (active low) for 15 kHz RGBS.
//
// A plain XNOR of HSYNC and VSYNC moves the falling edge by one HSYNC width
// during vertical sync; the TV's horizontal PLL follows it and the top of the
// picture bends. Here every line, VSYNC or not, starts with a falling edge
// exactly one line after the previous one.
// Author: RndMnkIII
//------------------------------------------------------------------------------
`default_nettype none

module analog_csync (
    input  wire clk,
    input  wire hsync,      // active high, synchronous to clk
    input  wire vsync,      // active high
    output reg  csync = 1'b1
);
    reg        hs_d = 1'b0;
    reg [15:0] cnt = 16'd0, period = 16'd0, width = 16'd0;
    wire rise = hsync && !hs_d;
    wire fall = !hsync && hs_d;
    // Serration during VSYNC: low until one HSYNC width before the next line.
    wire serration = rise || (cnt + 16'd1 < period - width);

    always @(posedge clk) begin
        hs_d <= hsync;
        cnt  <= rise ? 16'd0 : cnt + 16'd1;
        if (rise) period <= cnt + 16'd1;
        if (fall) width  <= cnt + 16'd1;
        csync <= ~(vsync ? serration : hsync);
    end
endmodule
`default_nettype wire
