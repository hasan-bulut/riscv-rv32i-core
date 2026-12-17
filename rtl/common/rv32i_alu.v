`timescale 1ns / 1ps

module rv32i_alu (
    input [31:0] a,
    input [31:0] b,
    input [3:0] alu_ctrl,
    output reg [31:0] result,
    output zero
);

    assign zero = result == 32'd0;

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
        case (alu_ctrl)
            ADD: begin
                result = a + b;
            end
            SUB: begin
                result = a - b;
            end
            SLL: begin
                result = a << b[4:0];
            end
            SLT: begin
                result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            end
            SLTU: begin
                result = (a < b) ? 32'd1 : 32'd0;
            end
            XOR: begin
                result = a ^ b;
            end
            SRL: begin
                result = a >> b[4:0];
            end
            SRA: begin
                result = $signed(a) >>> b[4:0];
            end
            OR: begin
                result = a | b;
            end
            AND: begin
                result = a & b;
            end
            default: begin
                result = 32'd0;
            end
        endcase
    end
endmodule
