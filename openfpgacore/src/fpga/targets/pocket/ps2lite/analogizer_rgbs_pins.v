//------------------------------------------------------------------------------
// analogizer_rgbs_pins.v - Analogizer video, RGBS only (no encoders, no
// scandoubler). Pin map as openFPGA_Pocket_Analogizer: RGB666 + composite sync.
// Author: RndMnkIII
//------------------------------------------------------------------------------
`default_nettype none

module analogizer_rgbs_pins (
    input  wire        ena,
    input  wire        dac_clk,     // 12.288 MHz, the 15 kHz pixel clock
    input  wire [23:0] rgb,
    input  wire        blank_n,
    input  wire        csync,
    inout  wire [7:0]  cart_tran_bank1,
    output wire        cart_tran_bank1_dir,
    inout  wire [7:0]  cart_tran_bank2,
    output wire        cart_tran_bank2_dir,
    inout  wire [7:0]  cart_tran_bank3,
    output wire        cart_tran_bank3_dir
);
    wire [5:0] r = rgb[23:18] & {6{blank_n}};
    wire [5:0] g = rgb[15:10] & {6{blank_n}};
    wire [5:0] b = rgb[7:2]   & {6{blank_n}};

    assign cart_tran_bank3     = ena ? {r, csync, 1'b1}              : 8'hzz;
    assign cart_tran_bank2     = ena ? {b[0], blank_n, g}            : 8'hzz;
    assign cart_tran_bank1     = ena ? {2'b00, dac_clk, b[5:1]}      : 8'hzz;
    assign cart_tran_bank1_dir = ena;
    assign cart_tran_bank2_dir = ena;
    assign cart_tran_bank3_dir = ena;
endmodule
`default_nettype wire
