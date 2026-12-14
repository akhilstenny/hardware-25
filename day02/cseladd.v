module top_module(
    input [31:0] a,
    input [31:0] b,
    output reg [31:0] sum
);
    wire [15:0] sumlower,sumupperwithzero,sumupperwithone;
    wire carry1,carry2,carry3;
    add16 lowerhalf(a[15:0],b[15:0],1'b0,sumlower,carry1);
    add16 upperhalfwith0(a[31:16],b[31:16],1'b0,sumupperwithzero,carry2);
    add16 upperhalfwith1(a[31:16],b[31:16],1'b1,sumupperwithone,carry3);
    always @(*) begin
        if(carry1==1'b0)
            sum={{sumupperwithzero},{sumlower}};
        if(carry1==1'b1)
            sum={{sumupperwithone},{sumlower}};
    end
endmodule
