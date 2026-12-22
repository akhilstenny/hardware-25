`timescale 1ns/1ps

module tb_regfile;
    reg         clk;
    reg         we;
    reg  [4:0]  rs1, rs2, rd;
    reg  [31:0] wd;
    wire [31:0] rd1, rd2;

    integer tests;
    integer errors;
    integer i,j;

    regfile dut (
        .clk(clk),
        .we(we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check;
        input [31:0]     exp_rd1;
        input [31:0]     exp_rd2;
        input [8*40-1:0] name;
        begin
            tests = tests + 1;
            if (rd1 !== exp_rd1 || rd2 !== exp_rd2) begin
                errors = errors + 1;
                $display("FAIL [%0s] rs1=%0d rs2=%0d: got rd1=%h rd2=%h | exp rd1=%h rd2=%h",
                         name, rs1, rs2, rd1, rd2, exp_rd1, exp_rd2);
            end else begin
                $display("PASS [%0s]: rd1=%h rd2=%h", name, rd1, rd2);
            end
        end
    endtask

    initial begin
        $dumpfile("tb_regfile.vcd");
        $dumpvars(0, tb_regfile);

        tests  = 0;
        errors = 0;
        we     = 1'b0;
        rs1    = 5'd0;
        rs2    = 5'd0;
        rd     = 5'd0;
        wd     = 32'd0;

        #1;
        check(32'd0, 32'd0, "1. x0 initial read is 0");

        @(negedge clk);
        we  = 1'b1;
        rd  = 5'd0;
        wd  = 32'hDEADBEEF;
        rs1 = 5'd0;
        rs2 = 5'd0;
        @(posedge clk);
        #1;
        check(32'd0, 32'd0, "2. x0 stays 0 after write");

        @(negedge clk);
        we = 1'b1;
        rd = 5'd5;
        wd = 32'd10;
        @(posedge clk);

        @(negedge clk);
        we = 1'b1;
        rd = 5'd6;
        wd = 32'd9;
        @(posedge clk);

        @(negedge clk);
        we  = 1'b0;
        rs1 = 5'd5;
        rs2 = 5'd6;
        #1;
        check(32'd10, 32'd9, "3a. async read x5, x6");

        #1;
        rs1 = 5'd6;
        rs2 = 5'd5;
        #1;
        check(32'd9, 32'd10, "3b. async swap x6, x5");

        @(negedge clk);
        we  = 1'b0;
        rd  = 5'd5;
        wd  = 32'h12345678;
        rs1 = 5'd5;
        rs2 = 5'd6;
        @(posedge clk);
        #1;
        check(32'd10, 32'd9, "4a. we=0 blocks write");

        @(negedge clk);
        we  = 1'b1;
        rd  = 5'd31;
        wd  = 32'hCAFEBABE;
        rs1 = 5'd31;
        rs2 = 5'd5;
        @(posedge clk);
        #1;
        check(32'hCAFEBABE, 32'd10, "4b. we=1 writes reg x31");

        @(negedge clk);
        we  = 1'b1;
        rd  = 5'd5;
        wd  = 32'd19;
        rs1 = 5'd5;
        rs2 = 5'd6;
        #1;
        check(32'd10, 32'd9, "5a. same-cycle pre-edge");

        @(posedge clk);
        #1;
        check(32'd19, 32'd9, "5b. same-cycle post-edge");
        

for (i = 1; i <= 31; i = i + 1) begin
    @(negedge clk);
    we = 1'b1;
    rd = i[4:0];
    wd = 32'hA0000000 + i; 
    @(posedge clk);
end

@(negedge clk);
we = 1'b0;
for (i = 1; i <= 31; i = i + 1) begin
    j   = 32 - i;           
    rs1 = i[4:0];
    rs2 = j[4:0];
    #1;
    check(32'hA0000000 + i, 32'hA0000000 + j, "6. all-regs readback");
end



        @(negedge clk);
        $display("Done: %0d tests, %0d errors", tests, errors);
        $finish;
    end
endmodule