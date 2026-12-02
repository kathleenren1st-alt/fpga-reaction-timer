`timescale 1ns / 1ps

`timescale 1ns / 1ps

module random_wait_tb;

    reg clk;
    reg reset;
    reg tick_1ms;
    reg start;

    wire wait_done;
    wire [12:0] wait_target;

    random_wait #(
        .BASE_MS(3),
        .STEP_MS(2)
    ) uut (
        .clk(clk),
        .reset(reset),
        .tick_1ms(tick_1ms),
        .start(start),
        .wait_done(wait_done),
        .wait_target(wait_target)
    );

    always #10 clk = ~clk;

    initial begin
        tick_1ms = 0;

        forever begin
            #80;
            tick_1ms = 1;
            #20;
            tick_1ms = 0;
        end
    end

    initial begin
        clk = 0;
        reset = 1;
        start = 0;

        #40;
        reset = 0;

        #70;

        start = 1;
        #20;
        start = 0;

        #1500;

        $stop;
    end

endmodule
