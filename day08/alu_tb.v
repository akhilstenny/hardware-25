`timescale 1ns/1ps

module tb_alu;
    reg  [31:0] a, b;
    reg  [1:0]  op;
    wire [31:0] result;
    wire        zero;

    integer tests;
    integer errors;

    alu dut (
        .a(a),
        .b(b),
        .op(op),
        .result(result),
        .zero(zero)
    );

    task check;
        input [1:0]      t_op;
        input [31:0]     t_a;
        input [31:0]     t_b;
        input [31:0]     exp_result;
        input            exp_zero;
        input [8*24-1:0] name;
        begin
            op = t_op;
            a  = t_a;
            b  = t_b;
            #1;
            tests = tests + 1;
            if (result !== exp_result || zero !== exp_zero) begin
                errors = errors + 1;
                $display("FAIL [%0s]: op=%b a=%h b=%h | got res=%h zero=%b | exp res=%h zero=%b",
                         name, t_op, t_a, t_b, result, zero, exp_result, exp_zero);
            end else begin
                $display("PASS [%0s]: res=%h zero=%b", name, result, zero);
            end
        end
    endtask

    initial begin
        $dumpfile("tb_alu.vcd");
        $dumpvars(0, tb_alu);

        tests  = 0;
        errors = 0;

        // ADD
        check(2'b00, 32'd15,       32'd27,       32'd42,        1'b0, "ADD normal");
        check(2'b00, 32'd0,        32'd0,        32'd0,         1'b1, "ADD 0 + 0");
        check(2'b00, 32'hFFFFFFFF, 32'd1,        32'd0,         1'b1, "ADD wrap to 0");

        // SUB (key tests for beq)
        check(2'b01, 32'd25,       32'd10,       32'd15,        1'b0, "SUB normal");
        check(2'b01, 32'd10,       32'd10,       32'd0,         1'b1, "SUB equal pos -> 0");
        check(2'b01, 32'hFFFFFFFB, 32'hFFFFFFFB, 32'd0,         1'b1, "SUB equal neg -> 0");
        check(2'b01, 32'd10,       32'd9,        32'd1,         1'b0, "SUB off-by-1");
        check(2'b01, 32'd0,        32'd1,        32'hFFFFFFFF,  1'b0, "SUB underflow -1");
        check(2'b01, 32'h80000000, 32'd0,        32'h80000000,  1'b0, "SUB MSB only set");

        // AND
        check(2'b10, 32'h0F0F0F0F, 32'h00FF00FF, 32'h000F000F,  1'b0, "AND normal");
        check(2'b10, 32'hAAAAAAAA, 32'h55555555, 32'd0,         1'b1, "AND disjoint -> 0");

        // OR
        check(2'b11, 32'h00000001, 32'h00000000, 32'h00000001,  1'b0, "OR LSB only set");
        check(2'b11, 32'd0,        32'd0,        32'd0,         1'b1, "OR 0 | 0 -> 0");

        $display("Done: %0d tests, %0d errors", tests, errors);
        $finish;
    end
endmodule