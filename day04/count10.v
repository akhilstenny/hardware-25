module top_module (
    input clk,
    input reset,        // Synchronous active-high reset
    output [3:0] q);
    dff1 ff1(~q[0],clk,reset,q[0]);
    dff1 ff2((q[0]^q[1])&~q[3],clk,reset,q[1]);
    dff1 ff3(q[2]^(q[1]&q[0]),clk,reset,q[2]);
    dff1 ff4((&q[2:0])|(q[3]&~q[2]&~q[1]&~q[0]),clk,reset,q[3]);
endmodule

module dff1(input d,input clock,input reset,output reg q);
    always @(posedge clock) begin
        if(reset)
            q<=1'b0;
        else
            q<=d;
    end
endmodule
