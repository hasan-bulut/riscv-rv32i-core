`timescale 1ns / 1ps

module rv32i_single_cycle (
    input clk,
    input rst,
    input [31:0] instr,
    input [31:0] mem_rdata,
    output reg [31:0] pc,
    output [31:0] mem_addr,
    output [31:0] mem_wdata,
    output mem_read,
    output mem_write
);

    wire [31:0] next_pc = (branch && alu_zero) ? (pc + imm_b) : (pc + 32'd4);

    always @(posedge clk) begin
        if (rst) begin
            pc <= 32'd0;
        end else begin
            pc <= next_pc;
        end
    end

    // Decoder Output Wire
    wire [6:0] opcode;
    wire [4:0] rd;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [2:0] funct3;
    wire [6:0] funct7;
    wire [31:0] imm_i;
    wire [31:0] imm_s;
    wire [31:0] imm_b;

    // Control Output Wire
    wire reg_write;
    wire alu_src;
    wire mem_to_reg;
    wire branch;
    wire [1:0] alu_op;

    // Alu Control Output Wire
    wire [3:0] alu_ctrl;

    // Regfile Output Wire
    wire [31:0] rd1;
    wire [31:0] rd2;

    // Alu Output Wire
    wire [31:0] alu_result;
    wire alu_zero;
    

    assign mem_addr  = alu_result;
    assign mem_wdata = rd2;

    rv32i_decoder u_rv32i_decoder (
        .instr(instr),

        .opcode(opcode),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .funct3(funct3),
        .funct7(funct7),
        .imm_i(imm_i),
        .imm_s(imm_s),
        .imm_b(imm_b)
    );

    rv32i_control u_rv32i_control (
        .opcode(opcode),

        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .alu_op(alu_op)
    );

    rv32i_alu_control u_rv32i_alu_control (
        .alu_op  (alu_op),
        .funct3  (funct3),
        .funct7_5(funct7[5]),

        .alu_ctrl(alu_ctrl)
    );

    rv32i_regfile u_rv32i_regfile (
        .clk(clk),
        .we (reg_write),
        .rs1(rs1),
        .rs2(rs2),
        .rd (rd),
        .wd ((mem_to_reg) ? mem_rdata : alu_result),

        .rd1(rd1),
        .rd2(rd2)
    );

    rv32i_alu u_rv32i_alu (
        .a(rd1),
        .b((alu_src == 0) ? rd2 : (mem_write ? imm_s : imm_i)),
        .alu_ctrl(alu_ctrl),

        .result(alu_result),
        .zero  (alu_zero)
    );


endmodule
