// Self-checking testbench for Analogizer PS/2 Lite. Run: sim/ps2lite/run.sh
`timescale 1ns/1ps
module tb;
    localparam integer CLK_HZ = 2_000_000;           // scaled: 500 ns per tick
    reg clk = 0; always #250 clk = ~clk;
    reg en = 0;
    reg kc = 1, kd = 1;                              // keyboard drives both
    reg mc_dev = 1, md_dev = 1;                      // mouse open collector
    wire mclk_oe, mdat_oe;
    wire mclk = mc_dev & ~mclk_oe, mdat = md_dev & ~mdat_oe;
    wire [31:0] kkey, kjoy, mkey, mjoy; wire [15:0] ktrig, mtrig;
    integer errors = 0;

    ps2_km_apf #(.CLK_HZ(CLK_HZ), .REPLY_TICKS(100_000)) dut (
        .clk(clk), .en(en), .kclk_i(kc), .kdat_i(kd), .mclk_i(mclk), .mdat_i(mdat),
        .mclk_oe(mclk_oe), .mdat_oe(mdat_oe),
        .kbd_key(kkey), .kbd_joy(kjoy), .kbd_trig(ktrig),
        .mouse_key(mkey), .mouse_joy(mjoy), .mouse_trig(mtrig));

    task check(input cond, input [255:0] what);
        if (!cond) begin errors = errors + 1; $display("FAIL: %0s", what); end
    endtask

    // ---- keyboard device
    task kbit(input b); begin kd = b; #20000; kc = 0; #40000; kc = 1; #20000; end endtask
    task kbyte(input [7:0] v); integer i; begin
        kbit(0); for (i = 0; i < 8; i = i + 1) kbit(v[i]); kbit(~^v); kbit(1);
        #100000;
    end endtask

    // ---- mouse device
    task mbit(input b); begin md_dev = b; #20000; mc_dev = 0; #40000; mc_dev = 1; #20000; end endtask
    task msend(input [7:0] v); integer i; begin
        mbit(0); for (i = 0; i < 8; i = i + 1) mbit(v[i]); mbit(~^v); mbit(1);
        #100000;
    end endtask
    task mrecv(output [7:0] v); integer i; reg b; begin
        wait (mclk_oe === 1'b1); wait (mclk_oe === 1'b0); #20000;   // request to send
        check(mdat == 0, "host start bit");
        for (i = 0; i < 9; i = i + 1) begin
            mc_dev = 0; #40000; mc_dev = 1; #20000; b = mdat; #20000; if (i < 8) v[i] = b;
        end
        mc_dev = 0; #40000; mc_dev = 1; #20000;                     // stop
        md_dev = 0; #20000; mc_dev = 0; #40000; mc_dev = 1; #20000; md_dev = 1; // ack
        #100000;
    end endtask

    reg [7:0] c;
    initial begin
        #100000; en = 1;
        // mouse init: answer every command (no wheel, so reset + enable)
        mrecv(c); check(c == 8'hFF, "mouse reset command");
        msend(8'hFA); msend(8'hAA); msend(8'h00);
        mrecv(c); check(c == 8'hF4, "mouse enable command");
        msend(8'hFA); #1000000;
        check(mkey[31:28] == 4'h5, "mouse present");

        // packet: left button, dx=+5, dy=+3 (PS/2 up)
        msend(8'h09); msend(8'h05); msend(8'h03); #6000000;
        check(mjoy[31:16] == 16'h0001, "left button");
        check($signed(mjoy[7:0]) == 5, "dx");
        check($signed(mtrig[7:0]) == -3, "dy inverted");
        check(mkey[15:0] == 1, "report counter");
        // large movement is split, nothing is lost: -200 => -127 then -73
        msend(8'h18); msend(8'h38); msend(8'h00); #2000000;
        check($signed(mjoy[7:0]) == -127, "clip first report");
        #6000000;
        check($signed(mjoy[7:0]) == -73, "remainder report");
        check(mjoy[31:16] == 16'h0000, "button released");

        // keyboard
        kbyte(8'h1D);                                   // W
        check(kkey[31:28] == 4'h4, "keyboard present");
        check(kjoy[31:24] == 8'h1A, "W usage");
        kbyte(8'h12);                                   // LShift
        check(kkey[7:0] == 8'h02, "shift modifier");
        kbyte(8'h1C); check(kjoy[23:16] == 8'h04, "A in second slot");
        kbyte(8'h1D); check(kjoy[31:16] == 16'h1A04, "typematic repeat ignored");
        kbyte(8'hF0); kbyte(8'h1D); check(kjoy[31:24] == 0 && kjoy[23:16] == 8'h04, "W released");
        kbyte(8'hF0); kbyte(8'h12); check(kkey[7:0] == 0, "shift released");
        kbyte(8'hE0); kbyte(8'h75); check(kjoy[31:24] == 8'h52, "up arrow");
        kbyte(8'hE0); kbyte(8'hF0); kbyte(8'h75); check(kjoy[31:24] == 0, "up released");
        kbyte(8'hE0); kbyte(8'h14); check(kkey[7:0] == 8'h10, "right ctrl");
        kbyte(8'hAA); check(kkey[7:0] == 0 && kjoy == 0 && ktrig == 0, "BAT releases all");

        en = 0; #10000;
        check(kkey == 0 && mkey == 0 && !mclk_oe && !mdat_oe, "disabled releases lines");
        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("%0d ERRORS", errors);
        $finish;
    end
    initial begin #400_000_000; $display("TIMEOUT"); $finish; end
endmodule
