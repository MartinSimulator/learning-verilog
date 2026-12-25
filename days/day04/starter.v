`timescale 1ns/1ps
`default_nettype none
module pixel_product(
    input wire [7:0] pixel,
    input wire signed [7:0] coeff,
    output wire signed [19:0] product
);
    wire signed [8:0] pixel_ex;
    wire signed [16:0] intermediate;

    assign pixel_ex = {1'b0, pixel};
    assign intermediate = $signed(pixel_ex) * $signed(coeff);
    assign product = {{3{intermediate[16]}}, intermediate}; // TODO: signed multiply with correct widening

endmodule
`default_nettype wire
