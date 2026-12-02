`timescale 1ns / 1ps

module clock_divider #(
    parameter COUNT_MAX = 49999
)(
    input clk,
    input reset,
    output reg tick_1ms
    );

reg [15:0] count;

always @(posedge clk)
begin
    if (reset)
    begin
        count <= 0;
        tick_1ms <= 0;
    end
    else
    begin
        if (count == COUNT_MAX)
        begin
            count <= 0;
            tick_1ms <= 1;
        end
        else
        begin
            count <= count + 1'b1;
            tick_1ms <= 0;
        end
    end
end

endmodule
