module top_module( 
    input [2:0] a, b,
    input cin,
    output [2:0] cout,
    output [2:0] sum );
    wire carry1,carry2;
    
    fadd add0(a[0],b[0],cin,sum[0],carry1);
    assign cout[0]=carry1;
    fadd add1(a[1],b[1],carry1,sum[1],carry2);
    assign cout[1]=carry2;
    fadd add2(a[2],b[2],carry2,sum[2],cout[2]);
endmodule
module fadd(input a,b,cin,output sum,cout);
    assign sum=a^b^cin;
    assign cout=a&b | a&cin | b&cin;
endmodule
