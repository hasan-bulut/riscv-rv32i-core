`timescale 1ns / 1ps

module ex_mem_reg (
    input clk,
    input rst,
    input [31:0] ex_alu_result,
    input [31:0] ex_write_data,
    input [4:0] ex_rd,
    input ex_reg_write,
    input ex_mem_read,
    input ex_mem_write,
    input ex_mem_to_reg,
    output reg [31:0] mem_alu_result,
    output reg [31:0] mem_write_data,
    output reg [4:0] mem_rd,
    output reg mem_reg_write,
    output reg mem_mem_read,
    output reg mem_mem_write,
    output reg mem_mem_to_reg
);

    always @(posedge clk) begin
        if (rst) begin
            mem_alu_result <= 32'd0;
            mem_write_data <= 32'd0;
            mem_rd <= 5'd0;
            mem_reg_write <= 0;
            mem_mem_read <= 0;
            mem_mem_write <= 0;
            mem_mem_to_reg <= 0;
        end else begin
            mem_alu_result <= ex_alu_result;
            mem_write_data <= ex_write_data;
            mem_rd <= ex_rd;
            mem_reg_write <= ex_reg_write;
            mem_mem_read <= ex_mem_read;
            mem_mem_write <= ex_mem_write;
            mem_mem_to_reg <= ex_mem_to_reg;
        end
    end
endmodule
