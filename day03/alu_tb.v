`timescale 1ns / 1ps

module alu_tb;
reg [31:0] a;
reg [31:0] b;
reg [1:0] op;
wire [31:0] result;

integer pass_count;
integer fail_count;

alu uut(.a(a),.b(b),.op(op),.result(result));

task check_alu;
input [31:0] in_a;
input [31:0] in_b;
input [1:0] in_op;
input [31:0] expected;
begin
    a=in_a;
    b=in_b;
    op=in_op;
    #10;

    if(result!==expected) begin
        $display("FAIL | op=%b a=0x%08h b=0x%08h | got=0x%08h expected=0x%08h",op,a,b,result,expected);
        fail_count=fail_count+1;
    end
    else begin
        $display("PASS | op=%b a=0x%08h b=0x%08h | result=0x%08h",op,a,b,result);
        pass_count=pass_count+1;
    end
end
endtask

initial begin
    $dumpfile("alu.vcd");
    $dumpvars(0,alu_tb);

    pass_count=0;
    fail_count=0;

    check_alu(32'd15,32'd27,2'b00,32'd42);
    check_alu(32'hFFFF_FFFF,32'd1,2'b00,32'h0000_0000);

    check_alu(32'd10,32'd4,2'b01,32'd6);
    check_alu(32'd3,32'd5,2'b01,32'hFFFF_FFFE);

    check_alu(32'hF0F0_AA55,32'h0FF0_F0F0,2'b10,32'h00F0_A050);

    check_alu(32'hF0F0_AA55,32'h0FF0_F0F0,2'b11,32'hFFF0_FAF5);

    $display("-------------------------------------------------");
    $display("Summary: %0d passed, %0d failed", pass_count,fail_count);
    if(fail_count==0)
    $display("RESULT: ALL TESTS PASSED");
    else
    $display("RESULT: SOME TESTS FAILED");

    $finish;
end

endmodule