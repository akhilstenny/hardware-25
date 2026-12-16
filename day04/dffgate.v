module top_module (
    input clk,
    input in, 
    output reg out);
wire w1;
    always @(posedge clk) begin
        out<=out^in;
    end
endmodule
