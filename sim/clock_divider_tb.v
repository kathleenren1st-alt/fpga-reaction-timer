`timescale 1ns / 1ps

module clock_divider_tb;

    reg clk;
    reg reset;

    wire tick_1ms;

    clock_divider #(
        .COUNT_MAX(4)
    ) uut (
        .clk(clk),
        .reset(reset),
        .tick_1ms(tick_1ms)
    );

    always #10 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        #40;

        reset = 0;

        #500;

        $stop;
    end

endmodule
