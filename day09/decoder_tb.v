`timescale 1ns/1ps

module tb_decoder;

    reg  [31:0] instr;
    wire [4:0]  rs1, rs2, rd;
    wire [2:0]  funct3;
    wire        reg_write, alu_src, mem_read, mem_write, mem_to_reg, branch;
    wire [1:0]  alu_op;

    integer tests;
    integer errors;

    decoder dut (
        .instr(instr),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .funct3(funct3),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .alu_op(alu_op)
    );

    task check(
        input [31:0]  t_instr,
        input         exp_rw,
        input         exp_as,
        input         exp_mr,
        input         exp_mw,
        input         exp_mtr,
        input         exp_br,
        input [1:0]   exp_op,
        input [191:0] name    
    );
        begin
            instr = t_instr;
            #10;
            tests = tests + 1;

            if (reg_write  !== exp_rw  || alu_src   !== exp_as ||
                mem_read   !== exp_mr  || mem_write !== exp_mw ||
                mem_to_reg !== exp_mtr || branch    !== exp_br ||
                alu_op     !== exp_op) begin
                errors = errors + 1;
                $display("FAIL %0s (instr=%h) | got rw=%b as=%b mr=%b mw=%b mtr=%b br=%b op=%b | exp %b %b %b %b %b %b %b",
                         name, t_instr,
                         reg_write, alu_src, mem_read, mem_write, mem_to_reg, branch, alu_op,
                         exp_rw, exp_as, exp_mr, exp_mw, exp_mtr, exp_br, exp_op);
            end else begin
                $display("PASS %0s (instr=%h)", name, t_instr);
            end
        end
    endtask

    initial begin
        $dumpfile("tb_decoder.vcd");
        $dumpvars(0, tb_decoder);

        tests  = 0;
        errors = 0;

        check(32'h006282b3,  1, 0, 0, 0, 0,  0, 2'b00, "add x5,x5,x6");
        check(32'h406282b3,  1, 0, 0, 0, 0,  0, 2'b01, "sub x5,x5,x6");
        check(32'h0062f2b3,  1, 0, 0, 0, 0,  0, 2'b10, "and x5,x5,x6");
        check(32'h0062e2b3,  1, 0, 0, 0, 0,  0, 2'b11, "or x5,x5,x6");

        check(32'hfff30313,  1, 1, 0, 0, 0,  0, 2'b00, "addi x6,x6,-1");
        check(32'h00f2f293,  1, 1, 0, 0, 0,  0, 2'b10, "andi x5,x5,15");
        check(32'h00f2e293,  1, 1, 0, 0, 0,  0, 2'b11, "ori x5,x5,15");

        check(32'h00812283,  1, 1, 1, 0, 1,  0, 2'b00, "lw x5,8(x2)");
        check(32'h00612423,  0, 1, 0, 1, 0,  0, 2'b00, "sw x6,8(x2)");
        check(32'h00628463,  0, 0, 0, 0, 0,  1, 2'b01, "beq x5,x6,+8");

        check(32'h00629463,  0, 0, 0, 0, 0,  0, 2'b00, "bne (unsupp f3)");
        check(32'h00000000,  0, 0, 0, 0, 0,  0, 2'b00, "zero (32'h0)");
        check(32'h0062c2b3,  0, 0, 0, 0, 0,  0, 2'b00, "xor (unsupp R)");
        check(32'h026282b3,  0, 0, 0, 0, 0,  0, 2'b00, "mul (unsupp f7)");

        $display("Done: %0d tests, %0d errors", tests, errors);
        $finish;
    end

endmodule