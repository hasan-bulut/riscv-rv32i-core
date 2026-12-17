`timescale 1ns / 1ps

module rv32i_regfile (
    input clk,
    input we,
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rd,
    input [31:0] wd,
    output [31:0] rd1,
    output [31:0] rd2
);

    reg [31:0] memory[31:0];

    assign rd1 = rs1 == 5'd0 ? 32'd0 : memory[rs1];
    assign rd2 = rs2 == 5'd0 ? 32'd0 : memory[rs2];

    always @(posedge clk) begin
        if (we && rd != 5'd0) begin
            memory[rd] <= wd;
        end
    end
endmodule
