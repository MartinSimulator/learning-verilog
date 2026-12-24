/* This module implements a 3-stage shift register. 
On reset set all outputs to zero. 
On each rising edge with en=1: q0 captures pixel, q1 captures old q0, q2 captures old q1. 
With en=0, hold all three. */

`timescale 1ns/1ps
`default_nettype none
module shift3(
    input wire clk, rst, en,
    input wire [7:0] pixel,
    output reg [7:0] q0, q1, q2
);
always @(posedge clk) begin
    if (rst) begin q0 <= 0; q1 <= 0; q2 <= 0; end
    // TODO: enabled shift; otherwise hold
    else if (en) begin
        q0 <= pixel;
        q1 <= q0;
        q2 <= q1;
    end
end
endmodule
`default_nettype wire
