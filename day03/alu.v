// Opcode Table:
// 2'b00 : ADD (a + b)
// 2'b01 : SUB (a - b)
// 2'b10 : AND (a & b)
// 2'b11 : OR  (a | b)

`timescale 1ns/1ps
module alu(input [31:0] a,input [31:0] b,input [1:0] op,output reg [31:0] result);
always @(*) begin
    case(op)
    2'b00: result=a+b;
    2'b01: result=a-b;
    2'b10: result=a&b;
    2'b11: result=a|b;
    default: result=32'd0;
    endcase
end
endmodule