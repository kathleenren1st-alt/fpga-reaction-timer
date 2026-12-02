`timescale 1ns / 1ps

module sevenseg_display #(
    parameter SCAN_BIT = 15
)(
    input clk,
    input reset,
    input [13:0] value,

    output reg [3:0] an,
    output reg [6:0] seg
    );

reg [3:0] digit0;
reg [3:0] digit1;
reg [3:0] digit2;
reg [3:0] digit3;

reg [29:0] bcd_shift;
integer i;

always @(*)
begin
    bcd_shift = 30'd0;
    bcd_shift[13:0] = value;

    for (i = 0; i < 14; i = i + 1)
    begin
        if (bcd_shift[17:14] >= 5)
            bcd_shift[17:14] = bcd_shift[17:14] + 3;

        if (bcd_shift[21:18] >= 5)
            bcd_shift[21:18] = bcd_shift[21:18] + 3;

        if (bcd_shift[25:22] >= 5)
            bcd_shift[25:22] = bcd_shift[25:22] + 3;

        if (bcd_shift[29:26] >= 5)
            bcd_shift[29:26] = bcd_shift[29:26] + 3;

        bcd_shift = bcd_shift << 1;
    end

    digit0 = bcd_shift[17:14];
    digit1 = bcd_shift[21:18];
    digit2 = bcd_shift[25:22];
    digit3 = bcd_shift[29:26];
end

reg [SCAN_BIT:0] scan_count;

always @(posedge clk)
begin
    if (reset)
        scan_count <= 0;
    else
        scan_count <= scan_count + 1'b1;
end

wire [1:0] scan_sel;

assign scan_sel = scan_count[SCAN_BIT:SCAN_BIT-1];

reg [3:0] current_digit;

always @(*)
begin
    case (scan_sel)

        2'b00:
        begin
            an = 4'b1110;
            current_digit = digit0;
        end

        2'b01:
        begin
            an = 4'b1101;
            current_digit = digit1;
        end

        2'b10:
        begin
            an = 4'b1011;
            current_digit = digit2;
        end

        2'b11:
        begin
            an = 4'b0111;
            current_digit = digit3;
        end

        default:
        begin
            an = 4'b1111;
            current_digit = 0;
        end

    endcase
end

always @(*)
begin
    case (current_digit)

        4'd0: seg = 7'b0000001;
        4'd1: seg = 7'b1001111;
        4'd2: seg = 7'b0010010;
        4'd3: seg = 7'b0000110;
        4'd4: seg = 7'b1001100;
        4'd5: seg = 7'b0100100;
        4'd6: seg = 7'b0100000;
        4'd7: seg = 7'b0001111;
        4'd8: seg = 7'b0000000;
        4'd9: seg = 7'b0000100;

        default:
            seg = 7'b1111111;

    endcase
end

endmodule
