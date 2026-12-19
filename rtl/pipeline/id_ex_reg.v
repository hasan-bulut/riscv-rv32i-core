`timescale 1ns / 1ps

module id_ex_reg (
    input clk,
    input rst,
    input flush,
    input [31:0] id_pc,
    input [31:0] id_rd1,
    input [31:0] id_rd2,
    input [31:0] id_imm,
    input [4:0] id_rs1,
    input [4:0] id_rs2,
    input [4:0] id_rd,
    input id_reg_write,
    input id_mem_read,
    input id_mem_write,
    input id_mem_to_reg,
    input id_branch,
    input id_alu_src,
    input [3:0] id_alu_ctrl,
    output reg [31:0] ex_pc,
    output reg [31:0] ex_rd1,
    output reg [31:0] ex_rd2,
    output reg [31:0] ex_imm,
    output reg [4:0] ex_rs1,
    output reg [4:0] ex_rs2,
    output reg [4:0] ex_rd,
    output reg ex_reg_write,
    output reg ex_mem_read,
    output reg ex_mem_write,
    output reg ex_mem_to_reg,
    output reg ex_branch,
    output reg ex_alu_src,
    output reg [3:0] ex_alu_ctrl
);

    always @(posedge clk) begin
        if (rst || flush) begin
            ex_pc <= 32'd0;
            ex_rd1 <= 32'd0;
            ex_rd2 <= 32'd0;
            ex_imm <= 32'd0;
            ex_rs1 <= 5'd0;
            ex_rs2 <= 5'd0;
            ex_rd <= 5'd0;
            ex_reg_write <= 0;
            ex_mem_read <= 0;
            ex_mem_write <= 0;
            ex_mem_to_reg <= 0;
            ex_branch <= 0;
            ex_alu_src <= 0;
            ex_alu_ctrl <= 4'd0;
        end else begin
            ex_pc <= id_pc;
            ex_rd1 <= id_rd1;
            ex_rd2 <= id_rd2;
            ex_imm <= id_imm;
            ex_rs1 <= id_rs1;
            ex_rs2 <= id_rs2;
            ex_rd <= id_rd;
            ex_reg_write <= id_reg_write;
            ex_mem_read <= id_mem_read;
            ex_mem_write <= id_mem_write;
            ex_mem_to_reg <= id_mem_to_reg;
            ex_branch <= id_branch;
            ex_alu_src <= id_alu_src;
            ex_alu_ctrl <= id_alu_ctrl;
        end
    end
endmodule
