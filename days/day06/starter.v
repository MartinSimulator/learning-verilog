/* 
    clk: clock
    rst: synchronous reset

    in_valid: from input circuit; sender has input ready to send to us
    in_ready: from us; we are ready to receive

    out_valid: from us; we are ready to send 
    out_ready: from receiver; receiver is ready to receive
*/

`timescale 1ns/1ps
`default_nettype none
module burst9(
    input wire clk, rst, in_valid, out_ready,
    output wire in_ready, out_valid
);

reg [3:0] count;

assign in_ready = rst ? 0 : (count < 4'b1001); // TODO
assign out_valid = rst ? 0 : (count == 4'b1001); // TODO: FSM + accepted-input counter

wire transfer_in = in_ready && in_valid;
wire transfer_out = out_ready && out_valid;

always @(posedge clk) begin
    if (rst) count <= 4'b0000;
    else if (transfer_in) count <= count + 4'b0001;
    else if (transfer_out) count <= 0; 
end 


endmodule
`default_nettype wire
