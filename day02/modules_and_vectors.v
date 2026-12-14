module top_module ( 
    input clk, 
    input [7:0] d, 
    input [1:0] sel, 
    output reg [7:0] q 
);
    wire[7:0] w1;
    wire [7:0]w2;
    wire [7:0] w3;
    my_dff8 instance1(.clk(clk),.d(d),.q(w1));
    my_dff8 instance2(.clk(clk),.d(w1),.q(w2));
    my_dff8 instance3(.clk(clk),.d(w2),.q(w3));
    always @(*) begin
        if(sel == 2'b00)
            q=d;
        if(sel == 2'b01)
            q=w1;
        if(sel == 2'b10)
            q=w2;
        if(sel == 2'b11)
            q=w3;
    end
endmodule
