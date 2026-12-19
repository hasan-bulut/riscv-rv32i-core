`timescale 1ns / 1ps

module rv32i_hazard_unit (
    input ex_mem_read,
    input [4:0] ex_rd,
    input [4:0] id_rs1,
    input [4:0] id_rs2,
    input id_uses_rs1,
    input id_uses_rs2,
    output pc_stall,
    output if_id_stall,
    output id_ex_flush
);

    wire rs1_match = id_uses_rs1 && (id_rs1 == ex_rd);
    wire rs2_match = id_uses_rs2 && (id_rs2 == ex_rd);
    wire load_use_hazard = ex_mem_read && (ex_rd != 5'd0) && (rs1_match || rs2_match);

    assign pc_stall = load_use_hazard;
    assign if_id_stall = load_use_hazard;
    assign id_ex_flush = load_use_hazard;
endmodule
