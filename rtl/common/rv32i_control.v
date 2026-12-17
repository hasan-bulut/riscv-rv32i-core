`timescale 1ns / 1ps

module rv32i_control (
    input [6:0] opcode,
    output reg reg_write,  // Sonucun hedef yazmaca (`rd`) yazılıp yazılmayacağını belirler
    output reg alu_src, // ALU'nun ikinci girişine `rs2`'nin mi (`0`), yoksa işaret genişletilmiş sabitin (`imm`) mi (`1`) gideceğini seçer
    output reg mem_read,  // Veri belleğinden okuma (`lw`) izinlerini açar
    output reg mem_write,  // Veri belleğe yazma (`sw`) izinlerini açar
    output reg mem_to_reg, // Yazmaca geri yazılacak verinin ALU sonucundan mı (`0`), yoksa bellekten okunan veriden mi (`1`) geleceğini seçer
    output reg branch, // Koşullu dallanma komutlarında (`beq` gibi) Program Sayacı (PC) yönlendirmesini yönetir
    output reg [1:0] alu_op  // ALU kontrol devresine komut grubunu bildiren 2-bitlik ara koddur
);

    localparam R_TYPE = 7'b0110011;
    localparam I_TYPE = 7'b0010011;
    localparam LOAD   = 7'b0000011;
    localparam STORE  = 7'b0100011;
    localparam BRANCH = 7'b1100011;

    always @(*) begin
        reg_write = 0;
        alu_src = 0;
        mem_read = 0;
        mem_write = 0;
        mem_to_reg = 0;
        branch = 0;
        alu_op = 2'd0;

        case (opcode)
            R_TYPE: begin
                alu_op = 2'b10;
                reg_write = 1;
            end
            I_TYPE: begin
                alu_op = 2'b11;
                reg_write = 1;
                alu_src = 1;
            end
            LOAD: begin
                alu_op = 2'b00;
                alu_src = 1;
                mem_read = 1;
                mem_to_reg = 1;
                reg_write = 1;
            end
            STORE: begin
                alu_op = 2'b00;
                alu_src = 1;
                mem_write = 1;
            end
            BRANCH: begin
                alu_op = 2'b01;
                branch = 1;
            end
        endcase
    end
endmodule
