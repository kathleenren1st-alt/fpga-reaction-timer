`timescale 1ns / 1ps

`timescale 1ns / 1ps

module top_tb;

reg clk;
reg reset;
reg start;
reg react;

wire go_led;
wire fail_led;

wire [3:0] an;
wire [6:0] seg;

top #(
    .DIV_COUNT_MAX(4),
    .WAIT_BASE_MS(3),
    .WAIT_STEP_MS(2),
    .SCAN_BIT(3)
) uut (
    .clk(clk),
    .reset(reset),
    .start(start),
    .react(react),

    .go_led(go_led),
    .fail_led(fail_led),

    .an(an),
    .seg(seg)
);

always #10 clk = ~clk;

initial begin

    clk = 0;
    reset = 1;
    start = 0;
    react = 0;

    #40;
    reset = 0;

    #60;

    start = 1;
    #20;
    start = 0;

    #1200;

    react = 1;
    #20;
    react = 0;

    #500;

    start = 1;
    #20;
    start = 0;

    #100;

    react = 1;
    #20;
    react = 0;

    #500;

    $stop;

end

endmodule
