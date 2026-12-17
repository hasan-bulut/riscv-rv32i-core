`timescale 1ns / 1ps

module tb_rv32i_single_cycle;
    // input
    reg clk;
    reg rst;
    wire [31:0] instr;
    wire [31:0] mem_rdata;
    // output
    wire [31:0] pc;
    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire mem_read;
    wire mem_write;


    reg [31:0] imem[31:0];
    reg [31:0] dmem[31:0];


    rv32i_single_cycle dut (
        .clk(clk),
        .rst(rst),
        .instr(instr),
        .mem_rdata(mem_rdata),
        .pc(pc),
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_read(mem_read),
        .mem_write(mem_write)
    );

    always #5 clk = ~clk;

    assign instr = imem[pc[31:2]];

    assign mem_rdata = mem_read ? dmem[mem_addr[31:2]] :32'b0;

    always @(posedge clk) begin
        if (mem_write) begin
            dmem[mem_addr[31:2]] <= mem_wdata;
        end
    end

    initial begin
        clk = 0;
        rst = 1;

        imem[0] = 32'h00500093;  // `addi x1, x0, 5` (x1 = 5)
        imem[1] = 32'h00A00113;  // `addi x2, x0, 10` (x2 = 10)
        imem[2] = 32'h002081B3;  // `add x3, x1, x2` (x3 = 15)
        imem[3] = 32'h00302023;  // `sw x3, 0(x0)` (dmem[0] = 15)
        imem[4] = 32'h00002203;  // `lw x4, 0(x0)` (x4 = 15)
        imem[5] = 32'h00418463;  // `beq x3, x4, 8` (x3 == x4 ise PC+8'e, yani imem[7]'ye atla)
        imem[6] = 32'h00100293;  // `addi x5, x0, 1` (atlanmalı!)
        imem[7] = 32'h00700293;  // `addi x5, x0, 7` (x5 = 7 olmalı)

        #15 rst = 0;

        #100;

        $finish;
    end

endmodule
