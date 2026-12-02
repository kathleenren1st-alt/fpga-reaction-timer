`timescale 1ns / 1ps

module reaction_counter(
    input clk,
    input reset,
    input tick_1ms,
    input reaction_enable,
    input reaction_clear,

    output reg [13:0] reaction_time
    );

always @(posedge clk)
begin
    if (reset)
        reaction_time <= 0;

    else if (reaction_clear)
        reaction_time <= 0;

    else if (reaction_enable && tick_1ms)
    begin
        if (reaction_time < 9999)
            reaction_time <= reaction_time + 1'b1;
        else
            reaction_time <= reaction_time;
    end
end

endmodule
