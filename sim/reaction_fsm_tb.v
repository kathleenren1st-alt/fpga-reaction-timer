`timescale 1ns / 1ps

`timescale 1ns / 1ps

module reaction_fsm_tb;

reg clk;
reg reset;
reg start;
reg react;
reg wait_done;

wire go_led;
wire fail_led;
wire reaction_enable;
wire reaction_clear;
wire random_start;

reaction_fsm uut (
    .clk(clk),
    .reset(reset),

    .start(start),
    .react(react),
    .wait_done(wait_done),

    .go_led(go_led),
    .fail_led(fail_led),

    .reaction_enable(reaction_enable),
    .reaction_clear(reaction_clear),

    .random_start(random_start)
);

always #10 clk = ~clk;

initial begin

    clk = 0;
    reset = 1;

    start = 0;
    react = 0;
    wait_done = 0;

    #40;
    reset = 0;

    #40;
    start = 1;
    #20;
    start = 0;

    #100;

    wait_done = 1;
    #20;
    wait_done = 0;

    #100;

    react = 1;
    #20;
    react = 0;

    #100;

    start = 1;
    #20;
    start = 0;

    #60;

    react = 1;
    #20;
    react = 0;

    #100;

    $stop;

end

endmodule
