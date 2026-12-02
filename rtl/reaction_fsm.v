`timescale 1ns / 1ps

module reaction_fsm(
    input clk,
    input reset,

    input start,
    input react,
    input wait_done,

    output reg go_led,
    output reg fail_led,

    output reg reaction_enable,
    output reg reaction_clear,

    output reg random_start
    );

reg [2:0] state;

parameter IDLE   = 3'b000;
parameter WAIT   = 3'b001;
parameter GO     = 3'b010;
parameter RESULT = 3'b011;
parameter FAIL   = 3'b100;

always @(posedge clk)
begin
    if (reset)
        state <= IDLE;
    else
    begin
        case (state)

        IDLE:
        begin
            if (start)
                state <= WAIT;
        end

        WAIT:
        begin
            if (react)
                state <= FAIL;
            else if (wait_done)
                state <= GO;
        end

        GO:
        begin
            if (react)
                state <= RESULT;
        end

        RESULT:
        begin
            if (start)
                state <= WAIT;
        end

        FAIL:
        begin
            if (start)
                state <= WAIT;
        end

        default:
            state <= IDLE;

        endcase
    end
end

always @(*)
begin
    go_led = 0;
    fail_led = 0;

    reaction_enable = 0;
    reaction_clear = 0;

    random_start = 0;

    case (state)

    IDLE:
    begin
        reaction_clear = 1;
    end

    WAIT:
    begin
        reaction_clear = 1;
    end

    GO:
    begin
        go_led = 1;
        reaction_enable = 1;
    end

    RESULT:
    begin

    end

    FAIL:
    begin
        fail_led = 1;
        reaction_clear = 1;
    end

    endcase

    if ((state == IDLE || state == RESULT || state == FAIL) && start)
        random_start = 1;
end

endmodule
