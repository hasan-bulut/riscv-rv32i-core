`timescale 1ns / 1ps

module rv32i_decoder (
    input  [31:0] instr,
    output [ 6:0] opcode,
    output [ 4:0] rd,
    output [ 4:0] rs1,
    output [ 4:0] rs2,
    output [ 2:0] funct3,
    output [ 6:0] funct7,
    output [31:0] imm_i,
    output [31:0] imm_s,
    output [31:0] imm_b
);

    assign opcode = instr[6:0];
    assign rd = instr[11:7];
    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign funct3 = instr[14:12];
    assign funct7 = instr[31:25];
    assign imm_i = {{20{instr[31]}}, instr[31:20]};
    assign imm_s = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    assign imm_b = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};

endmodule
