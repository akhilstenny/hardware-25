`timescale 1ns/1ps

module decoder (
    input  [31:0] instr,
    output [4:0]  rs1,
    output [4:0]  rs2,
    output [4:0]  rd,
    output [2:0]  funct3,
    output reg    reg_write,
    output reg    alu_src,
    output reg    mem_read,
    output reg    mem_write,
    output reg    mem_to_reg,
    output reg    branch,
    output reg [1:0] alu_op
);
    wire [6:0] opcode = instr[6:0];
    wire [6:0] funct7 = instr[31:25];

    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign rd     = instr[11:7];
    assign funct3 = instr[14:12];

    always @(*) begin
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;
        branch     = 1'b0;
        alu_op     = 2'b00;

        case (opcode)
            7'b0110011: begin 
                case (funct3)
                    3'b000: begin
                        if (funct7 == 7'b0000000) begin    
                            reg_write = 1'b1;
                            alu_op    = 2'b00;
                        end else if (funct7 == 7'b0100000) begin 
                            reg_write = 1'b1;
                            alu_op    = 2'b01;
                        end
                    end
                    3'b111: if (funct7 == 7'b0000000) begin  
                        reg_write = 1'b1;
                        alu_op    = 2'b10;
                    end
                    3'b110: if (funct7 == 7'b0000000) begin  
                        reg_write = 1'b1;
                        alu_op    = 2'b11;
                    end
                    default: ; 
                endcase
            end

            7'b0010011: begin 
                case (funct3)
                    3'b000: begin 
                        reg_write = 1'b1;
                        alu_src   = 1'b1;
                        alu_op    = 2'b00;
                    end
                    3'b111: begin 
                        reg_write = 1'b1;
                        alu_src   = 1'b1;
                        alu_op    = 2'b10;
                    end
                    3'b110: begin 
                        reg_write = 1'b1;
                        alu_src   = 1'b1;
                        alu_op    = 2'b11;
                    end
                    default: ; 
                endcase
            end

            7'b0000011: begin 
                if (funct3 == 3'b010) begin
                    reg_write  = 1'b1;
                    alu_src    = 1'b1;
                    mem_read   = 1'b1;
                    mem_to_reg = 1'b1;
                    alu_op     = 2'b00;
                end
            end

            7'b0100011: begin 
                if (funct3 == 3'b010) begin
                    alu_src   = 1'b1;
                    mem_write = 1'b1;
                    alu_op    = 2'b00;
                end
            end

            7'b1100011: begin 
                if (funct3 == 3'b000) begin
                    branch = 1'b1;
                    alu_op = 2'b01; 
                end
            end

            default: ;
        endcase
    end
endmodule