module top_module (
    input clk,
    input reset,
    input [7:0] d,
    output reg [7:0] q
);
    always @(negedge clk) begin
        if(reset==1'b0)
            q<=d;
        else
            q<=8'b00110100;
    end
endmodule
