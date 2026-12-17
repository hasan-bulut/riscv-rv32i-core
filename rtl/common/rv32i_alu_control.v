`timescale 1ns / 1ps

module rv32i_alu_control (
    input [1:0] alu_op,
    input [2:0] funct3,
    input funct7_5,  // (funct7[5] biti)
    output reg [3:0] alu_ctrl
);

    localparam ADD  = 4'b0000;
    localparam SUB  = 4'b0001;
    localparam SLL  = 4'b0010;
    localparam SLT  = 4'b0011;
    localparam SLTU = 4'b0100;
    localparam XOR  = 4'b0101;
    localparam SRL  = 4'b0110;
    localparam SRA  = 4'b0111;
    localparam OR   = 4'b1000;
    localparam AND  = 4'b1001;

    always @(*) begin
        alu_ctrl = ADD;
        if (alu_op == 2'b01) begin
            alu_ctrl = SUB;
        end else if (alu_op[1]) begin  // alu_op: 2'b10 veya 2'b11
            case (funct3)
                3'b000: begin
                    alu_ctrl = (alu_op == 2'b10 && funct7_5) ? SUB : ADD;
                end
                3'b001: begin
                    alu_ctrl = SLL;
                end
                3'b010: begin
                    alu_ctrl = SLT;
                end
                3'b011: begin
                    alu_ctrl = SLTU;
                end
                3'b100: begin
                    alu_ctrl = XOR;
                end
                3'b101: begin
                    alu_ctrl = (funct7_5) ? SRA : SRL;
                end
                3'b110: begin
                    alu_ctrl = OR;
                end
                3'b111: begin
                    alu_ctrl = AND;
                end
            endcase
        end
    end


endmodule
