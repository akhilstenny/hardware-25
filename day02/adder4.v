module top_module (
    input [3:0] x,
    input [3:0] y, 
    output [4:0] sum);
    wire carry1,carry2,carry3;
    fadd add1(x[0],y[0],1'b0,sum[0],carry1);
    fadd add2(x[1],y[1],carry1,sum[1],carry2);
    fadd add3(x[2],y[2],carry2,sum[2],carry3);
    fadd add4(x[3],y[3],carry3,sum[3],sum[4]);
endmodule
module fadd(input a,b,cin,output sum,cout);
    assign sum=a^b^cin;
    assign cout=a&b | a&cin | b&cin;
endmodule

