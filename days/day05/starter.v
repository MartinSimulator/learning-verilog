`timescale 1ns/1ps
`default_nettype none
module pipe_madd(
    input wire clk, rst, in_valid,
    input wire [7:0] pixel,
    input wire signed [7:0] coeff, bias,
    output reg out_valid,
    output reg signed [19:0] result
);
// TODO: product register, matching bias register, stage-valid register


wire signed [8:0] pixel_extended;
assign pixel_extended = {1'b0, pixel};

wire signed [16:0] mul_prod;
wire signed [19:0] mul_prod_extended;
assign mul_prod = $signed(coeff) * $signed(pixel_extended);
assign mul_prod_extended = {{3{mul_prod[16]}}, mul_prod};

reg signed [19:0] s1mul_prod;

reg signed [7:0] s1bias;

wire signed [19:0] add_sum;
assign add_sum = s1mul_prod + s1bias;

reg valid_stage1;

always @(posedge clk) begin
    if (rst) begin result <= 0; out_valid <= 0; valid_stage1 <= 0; s1mul_prod <= 0; s1bias <= 0; end
    else begin 
        s1mul_prod <= mul_prod_extended;
        s1bias <= bias;
        result <= add_sum;
        out_valid <= valid_stage1;
        valid_stage1 <= in_valid;

    end
end
endmodule
`default_nettype wire
