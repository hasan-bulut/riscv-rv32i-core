`timescale 1ns / 1ps

module rv32i_forwarding_unit (
    input [4:0] ex_rs1,
    input [4:0] ex_rs2,
    input [4:0] mem_rd,
    input [4:0] wb_rd,
    input mem_reg_write,
    input wb_reg_write,
    output reg [1:0] fwd_a,
    output reg [1:0] fwd_b
);

    localparam FWD_NONE = 2'b00;
    localparam FWD_WB   = 2'b01;
    localparam FWD_MEM  = 2'b10;

    always @(*) begin
        if (mem_reg_write && mem_rd != 5'd0 && ex_rs1 == mem_rd) begin
            fwd_a = FWD_MEM;
        end else if (wb_reg_write && wb_rd != 5'd0 && ex_rs1 == wb_rd) begin
            fwd_a = FWD_WB;
        end else begin
            fwd_a = FWD_NONE;
        end

        if (mem_reg_write && mem_rd != 5'd0 && ex_rs2 == mem_rd) begin
            fwd_b = FWD_MEM;
        end else if (wb_reg_write && wb_rd != 5'd0 && ex_rs2 == wb_rd) begin
            fwd_b = FWD_WB;
        end else begin
            fwd_b = FWD_NONE;
        end
    end
endmodule
