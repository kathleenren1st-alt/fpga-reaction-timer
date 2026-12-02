`timescale 1ns / 1ps

`timescale 1ns / 1ps

module sevenseg_display_tb;

reg clk;
reg reset;
reg [13:0] value;

wire [3:0] an;
wire [6:0] seg;

sevenseg_display #(
    .SCAN_BIT(3)
) uut (
    .clk(clk),
    .reset(reset),
    .value(value),
    .an(an),
    .seg(seg)
);

always #10 clk = ~clk;

initial begin

    clk = 0;
    reset = 1;
    value = 0;

    #40;
    reset = 0;

    value = 14'd237;

    #1000;

    value = 14'd1584;

    #1000;

    value = 14'd9999;

    #1000;

    $stop;

end

endmodule
