`timescale 1ns/1ps
`default_nettype none
module mac9(
    input wire clk, rst, in_valid,
    output wire in_ready,
    output wire out_valid,
    input wire out_ready,
    input wire [7:0] pixel,
    input wire signed [7:0] coeff,
    output reg signed [19:0] result
);

reg [3:0] count;

assign in_ready = rst ? 0 : (count < 4'b1001);
assign out_valid = rst ? 0: (count == 4'b1001);

wire transfer_in = (in_ready && in_valid);
wire transfer_out = (out_ready && out_valid);

wire signed [8:0] pix_ext = {1'b0, pixel};

wire signed [16:0] prod = pix_ext * coeff;
wire signed [19:0] prod_ext = {{3{prod[16]}}, prod};

always @(posedge clk) begin

    if (rst) begin count <= 0; result <= 0; result <= 0; end

    else if (transfer_out) begin
        result <= 0;
        count <= 0;
    end

    else if (transfer_in) begin
        count <= count + 1;
        result <= result + prod_ext;
    end

end

endmodule
`default_nettype wire
