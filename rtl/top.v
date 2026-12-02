`timescale 1ns / 1ps

module top #(
    parameter DIV_COUNT_MAX = 49999,
    parameter WAIT_BASE_MS  = 1000,
    parameter WAIT_STEP_MS  = 1000,
    parameter SCAN_BIT      = 15
)(
    input clk,
    input reset,
    input start,
    input react,

    output go_led,
    output fail_led,

    output [3:0] an,
    output [6:0] seg
    );

wire tick_1ms;

wire wait_done;
wire [12:0] wait_target;

wire reaction_enable;
wire reaction_clear;
wire random_start;

wire [13:0] reaction_time;

clock_divider #(
    .COUNT_MAX(DIV_COUNT_MAX)
) U_CLOCK_DIVIDER (
    .clk(clk),
    .reset(reset),
    .tick_1ms(tick_1ms)
);

random_wait #(
    .BASE_MS(WAIT_BASE_MS),
    .STEP_MS(WAIT_STEP_MS)
) U_RANDOM_WAIT (
    .clk(clk),
    .reset(reset),
    .tick_1ms(tick_1ms),
    .start(random_start),

    .wait_done(wait_done),
    .wait_target(wait_target)
);

reaction_fsm U_REACTION_FSM (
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

reaction_counter U_REACTION_COUNTER (
    .clk(clk),
    .reset(reset),
    .tick_1ms(tick_1ms),

    .reaction_enable(reaction_enable),
    .reaction_clear(reaction_clear),

    .reaction_time(reaction_time)
);

sevenseg_display #(
    .SCAN_BIT(SCAN_BIT)
) U_SEVENSEG_DISPLAY (
    .clk(clk),
    .reset(reset),
    .value(reaction_time),

    .an(an),
    .seg(seg)
);

endmodule
