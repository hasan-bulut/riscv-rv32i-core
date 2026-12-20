`timescale 1ns / 1ps

module rv32i_pipeline (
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

    // --- Internal Wire Declarations ---
    // IF / Hazard Wires
    wire branch_taken;
    wire [31:0] if_pc;
    wire [31:0] if_pc4;
    wire [31:0] if_instr;
    wire pc_stall;
    wire [31:0] next_pc;

    // IF/ID Wires
    wire if_id_stall;
    wire [31:0] id_pc;
    wire [31:0] id_pc4;
    wire [31:0] id_instr;

    // ID Wires
    wire [6:0] id_opcode;
    wire [4:0] id_rd;
    wire [4:0] id_rs1;
    wire [4:0] id_rs2;
    wire [2:0] id_funct3;
    wire [6:0] id_funct7;
    wire [31:0] id_imm_i;
    wire [31:0] id_imm_s;
    wire [31:0] id_imm_b;
    wire id_reg_write;
    wire id_alu_src;
    wire id_mem_read;
    wire id_mem_write;
    wire id_mem_to_reg;
    wire id_branch;
    wire [1:0] id_alu_op;
    wire [3:0] id_alu_ctrl;
    wire [31:0] id_rd1;
    wire [31:0] id_rd2;
    wire id_uses_rs1;
    wire id_uses_rs2;

    // ID/EX Wires
    wire id_ex_flush;
    wire [31:0] ex_pc;
    wire [31:0] ex_rd1;
    wire [31:0] ex_rd2;
    wire [31:0] ex_imm;
    wire [4:0] ex_rs1;
    wire [4:0] ex_rs2;
    wire [4:0] ex_rd;
    wire ex_reg_write;
    wire ex_mem_read;
    wire ex_mem_write;
    wire ex_mem_to_reg;
    wire ex_branch;
    wire ex_alu_src;
    wire [3:0] ex_alu_ctrl;

    // EX Wires
    wire [31:0] ex_alu_result;
    wire ex_alu_zero;
    wire [1:0] fwd_a;
    wire [1:0] fwd_b;
    wire [31:0] ex_a;
    wire [31:0] ex_b;

    // EX/MEM Wires
    wire [31:0] mem_alu_result;
    wire [31:0] mem_write_data;
    wire [4:0] mem_rd;
    wire mem_reg_write;
    wire mem_mem_read;
    wire mem_mem_write;
    wire mem_mem_to_reg;

    // MEM/WB Wires
    wire [31:0] wb_alu_result;
    wire [31:0] wb_rdata;
    wire [4:0] wb_rd;
    wire wb_reg_write;
    wire wb_mem_to_reg;
    wire [31:0] wb_wdata;

    // --- IF Stage ---
    assign branch_taken = (ex_branch && ex_alu_zero);
    assign if_pc = pc;
    assign if_pc4 = if_pc + 32'd4;
    assign if_instr = instr;
    assign next_pc = branch_taken ? (ex_pc + ex_imm) : !pc_stall ? if_pc4 : pc;

    always @(posedge clk) begin
        if (rst) begin
            pc <= 32'd0;
        end else begin
            pc <= next_pc;
        end
    end

    // --- IF/ID Stage ---
    if_id_reg u_if_id_reg (
        .clk(clk),
        .rst(rst),
        .stall(if_id_stall),
        .flush(branch_taken),
        .pc_in(if_pc),
        .pc4_in(if_pc4),
        .instr_in(if_instr),

        .pc_out(id_pc),
        .pc4_out(id_pc4),
        .instr_out(id_instr)
    );

    // --- ID Stage ---
    assign id_uses_rs1 = (id_opcode == 7'b0110011) ||  // R_TYPE
        (id_opcode == 7'b0010011) ||  // I_TYPE
        (id_opcode == 7'b0000011) ||  // LOAD
        (id_opcode == 7'b0100011) ||  // STORE
        (id_opcode == 7'b1100011);  // BRANCH
    assign id_uses_rs2 = (id_opcode == 7'b0110011) ||  // R_TYPE
        (id_opcode == 7'b0100011) ||  // STORE
        (id_opcode == 7'b1100011);  // BRANCH

    rv32i_decoder u_rv32i_decoder (
        .instr(id_instr),

        .opcode(id_opcode),
        .rd(id_rd),
        .rs1(id_rs1),
        .rs2(id_rs2),
        .funct3(id_funct3),
        .funct7(id_funct7),
        .imm_i(id_imm_i),
        .imm_s(id_imm_s),
        .imm_b(id_imm_b)
    );

    rv32i_control u_rv32i_control (
        .opcode(id_opcode),

        .reg_write(id_reg_write),
        .alu_src(id_alu_src),
        .mem_read(id_mem_read),
        .mem_write(id_mem_write),
        .mem_to_reg(id_mem_to_reg),
        .branch(id_branch),
        .alu_op(id_alu_op)
    );

    rv32i_alu_control u_rv32i_alu_control (
        .alu_op  (id_alu_op),
        .funct3  (id_funct3),
        .funct7_5(id_funct7[5]),

        .alu_ctrl(id_alu_ctrl)
    );

    rv32i_regfile u_rv32i_regfile (
        .clk(clk),
        .we (wb_reg_write),
        .rs1(id_rs1),
        .rs2(id_rs2),
        .rd (wb_rd),
        .wd (wb_wdata),

        .rd1(id_rd1),
        .rd2(id_rd2)
    );

    // --- ID/EX Stage ---
    id_ex_reg u_id_ex_reg (
        .clk(clk),
        .rst(rst),
        .flush(id_ex_flush || branch_taken),
        .id_pc(id_pc),
        .id_rd1(id_rd1),
        .id_rd2(id_rd2),
        .id_imm(id_mem_write ? id_imm_s : id_branch ? id_imm_b : id_imm_i),
        .id_rs1(id_rs1),
        .id_rs2(id_rs2),
        .id_rd(id_rd),
        .id_reg_write(id_reg_write),
        .id_mem_read(id_mem_read),
        .id_mem_write(id_mem_write),
        .id_mem_to_reg(id_mem_to_reg),
        .id_branch(id_branch),
        .id_alu_src(id_alu_src),
        .id_alu_ctrl(id_alu_ctrl),

        .ex_pc(ex_pc),
        .ex_rd1(ex_rd1),
        .ex_rd2(ex_rd2),
        .ex_imm(ex_imm),
        .ex_rs1(ex_rs1),
        .ex_rs2(ex_rs2),
        .ex_rd(ex_rd),
        .ex_reg_write(ex_reg_write),
        .ex_mem_read(ex_mem_read),
        .ex_mem_write(ex_mem_write),
        .ex_mem_to_reg(ex_mem_to_reg),
        .ex_branch(ex_branch),
        .ex_alu_src(ex_alu_src),
        .ex_alu_ctrl(ex_alu_ctrl)
    );

    rv32i_hazard_unit u_rv32i_hazard_unit (
        .ex_mem_read(ex_mem_read),
        .ex_rd(ex_rd),
        .id_rs1(id_rs1),
        .id_rs2(id_rs2),
        .id_uses_rs1(id_uses_rs1),
        .id_uses_rs2(id_uses_rs2),

        .pc_stall(pc_stall),
        .if_id_stall(if_id_stall),
        .id_ex_flush(id_ex_flush)
    );

    // --- EX Stage ---
    assign ex_a = (fwd_a == 2'b00) ? ex_rd1 :
                  (fwd_a == 2'b01) ? wb_wdata :
                  (fwd_a == 2'b10) ? mem_alu_result : 32'd0;

    assign ex_b = (fwd_b == 2'b00) ? ex_rd2 :
                  (fwd_b == 2'b01) ? wb_wdata :
                  (fwd_b == 2'b10) ? mem_alu_result : 32'd0;

    rv32i_forwarding_unit u_rv32i_forwarding_unit (
        .ex_rs1(ex_rs1),
        .ex_rs2(ex_rs2),
        .mem_rd(mem_rd),
        .wb_rd(wb_rd),
        .mem_reg_write(mem_reg_write),
        .wb_reg_write(wb_reg_write),

        .fwd_a(fwd_a),
        .fwd_b(fwd_b)
    );

    rv32i_alu u_rv32i_alu (
        .a(ex_a),
        .b((ex_alu_src == 0) ? ex_b : ex_imm),
        .alu_ctrl(ex_alu_ctrl),

        .result(ex_alu_result),
        .zero  (ex_alu_zero)
    );

    // --- EX/MEM Stage ---
    assign mem_addr  = mem_alu_result;
    assign mem_wdata = mem_write_data;
    assign mem_read  = mem_mem_read;
    assign mem_write = mem_mem_write;

    ex_mem_reg u_ex_mem_reg (
        .clk(clk),
        .rst(rst),
        .ex_alu_result(ex_alu_result),
        .ex_write_data(ex_b),
        .ex_rd(ex_rd),
        .ex_reg_write(ex_reg_write),
        .ex_mem_read(ex_mem_read),
        .ex_mem_write(ex_mem_write),
        .ex_mem_to_reg(ex_mem_to_reg),

        .mem_alu_result(mem_alu_result),
        .mem_write_data(mem_write_data),
        .mem_rd(mem_rd),
        .mem_reg_write(mem_reg_write),
        .mem_mem_read(mem_mem_read),
        .mem_mem_write(mem_mem_write),
        .mem_mem_to_reg(mem_mem_to_reg)
    );

    // --- MEM/WB Stage ---
    assign wb_wdata = wb_mem_to_reg ? wb_rdata : wb_alu_result;

    mem_wb_reg u_mem_wb_reg (
        .clk(clk),
        .rst(rst),
        .mem_alu_result(mem_alu_result),
        .mem_rdata(mem_rdata),
        .mem_rd(mem_rd),
        .mem_reg_write(mem_reg_write),
        .mem_mem_to_reg(mem_mem_to_reg),

        .wb_alu_result(wb_alu_result),
        .wb_rdata(wb_rdata),
        .wb_rd(wb_rd),
        .wb_reg_write(wb_reg_write),
        .wb_mem_to_reg(wb_mem_to_reg)
    );

endmodule
