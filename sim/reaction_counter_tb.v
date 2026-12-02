`timescale 1ns / 1ps

`timescale 1ns / 1ps

module reaction_counter_tb;

reg clk;
reg reset;
reg tick_1ms;
reg reaction_enable;
reg reaction_clear;

wire [13:0] reaction_time;

reaction_counter uut (
    .clk(clk),
    .reset(reset),
    .tick_1ms(tick_1ms),
    .reaction_enable(reaction_enable),
    .reaction_clear(reaction_clear),
    .reaction_time(reaction_time)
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
    reaction_enable = 0;
    reaction_clear = 0;

    #40;
    reset = 0;

    reaction_clear = 1;
    #60;
    reaction_clear = 0;

    reaction_enable = 1;

    #550;

    reaction_enable = 0;

    #200;

    reaction_clear = 1;
    #40;
    reaction_clear = 0;

    #100;

    $stop;

end

endmodule
