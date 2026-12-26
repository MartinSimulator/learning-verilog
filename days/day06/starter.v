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

wire collecting = in_ready && in_valid;
wire holding = out_ready && out_valid;

reg count;

assign in_ready = 1'b0; // TODO
assign out_valid = 1'b0; // TODO: FSM + accepted-input counter

always @* begin
    
end

always @(posedge clk) begin

end 


endmodule
`default_nettype wire
