module top_module(
    input [31:0] a,
    input [31:0] b,
    input sub,
    output [31:0] sum
);
    wire [15:0] sumupper,sumlower;
    wire [31:0] inputb;
    wire carry1,carry2;
    assign inputb=b^{32{sub}};
        add16 instancelower(a[15:0],inputb[15:0],sub,sumlower,carry1);
    add16 instanceupper(a[31:16],inputb[31:16],carry1,sumupper,carry2);
    assign sum={{sumupper},{sumlower}};
endmodule
