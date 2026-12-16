module top_module (
    input clk,
    input reset,      // Synchronous active-high reset
    output [3:0] q);
    wire w1,w2,w3,w4;
    dffpos ff1(~q[0],clk,reset,q[0]);
    dffpos ff2(q[0]^q[1],clk,reset,q[1]);
    dffpos ff3(q[2]^(q[1]&q[0]),clk,reset,q[2]);
    dffpos ff4(q[3]^(&q[2:0]),clk,reset,q[3]);
    
endmodule

module dffpos(input d,input clock,input r,output reg q);
    always@ (posedge clock) begin
        if(r)
            q<=1'b0;
        else
            q<=d;
    end
endmodule
