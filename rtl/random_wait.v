`timescale 1ns / 1ps

module random_wait #(
    parameter BASE_MS = 1000,
    parameter STEP_MS = 1000
)(
    input clk,
    input reset,
    input tick_1ms,
    input start,

    output reg wait_done,
    output reg [12:0] wait_target
    );

reg [1:0] random_counter;
reg [12:0] elapsed_ms;
reg waiting;

always @(posedge clk)
begin
    if (reset)
        random_counter <= 0;
    else
        random_counter <= random_counter + 1'b1;
end

always @(posedge clk)
begin
    if (reset)
    begin
        elapsed_ms <= 0;
        wait_target <= BASE_MS;
        waiting <= 0;
        wait_done <= 0;
    end
    else
    begin

        wait_done <= 0;

        if (start)
        begin
            elapsed_ms <= 0;
            waiting <= 1;

            case (random_counter[1:0])
                2'b00: wait_target <= BASE_MS;
                2'b01: wait_target <= BASE_MS + STEP_MS;
                2'b10: wait_target <= BASE_MS + 2*STEP_MS;
                2'b11: wait_target <= BASE_MS + 3*STEP_MS;
            endcase
        end

        else if (waiting && tick_1ms)
        begin
            if (elapsed_ms == wait_target - 1)
            begin
                elapsed_ms <= 0;
                waiting <= 0;
                wait_done <= 1;
            end
            else
                elapsed_ms <= elapsed_ms + 1'b1;
        end
    end
end

endmodule
