`timescale 1ns / 1ps

module mem_wb_reg (
    input clk,
    input rst,
    input [31:0] mem_alu_result,
    input [31:0] mem_rdata,
    input [4:0] mem_rd,
    input mem_reg_write,
    input mem_mem_to_reg,
    output reg [31:0] wb_alu_result,
    output reg [31:0] wb_rdata,
    output reg [4:0] wb_rd,
    output reg wb_reg_write,
    output reg wb_mem_to_reg
);

    always @(posedge clk) begin
        if (rst) begin
            wb_alu_result <= 32'd0;
            wb_rdata <= 32'd0;
            wb_rd <= 5'd0;
            wb_reg_write <= 0;
            wb_mem_to_reg <= 0;
        end else begin
            wb_alu_result <= mem_alu_result;
            wb_rdata <= mem_rdata;
            wb_rd <= mem_rd;
            wb_reg_write <= mem_reg_write;
            wb_mem_to_reg <= mem_mem_to_reg;
        end
    end
endmodule
