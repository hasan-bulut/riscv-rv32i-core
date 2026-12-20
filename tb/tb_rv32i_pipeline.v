`timescale 1ns / 1ps

module tb_rv32i_pipeline;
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


    rv32i_pipeline dut (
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

    always #1 clk = ~clk;

    assign instr = imem[pc[31:2]];

    assign mem_rdata = mem_read ? dmem[mem_addr[31:2]] : 32'b0;

    always @(posedge clk) begin
        if (mem_write) begin
            dmem[mem_addr[31:2]] <= mem_wdata;
        end
    end

    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            imem[i] = 32'h00000013;
            dmem[i] = 32'd0;
        end

        clk = 0;
        rst = 1;

        imem[0] = 32'h00500093;  // `addi x1, x0, 5`
        imem[1] = 32'h00A00113;  // `addi x2, x0, 10`
        imem[2] = 32'h002081B3;  // `add x3, x1, x2` (Forwarding testi → x3 = 15)
        imem[3] = 32'h00302023;  // `sw x3, 0(x0)` (Forwarding ile belleğe yazma → dmem[0] = 15)
        imem[4] = 32'h00002203;  // `lw x4, 0(x0)` (x4 = 15)
        imem[5] = 32'h00120293;  // `addi x5, x4, 1` (Load-Use Stall + Forwarding → x5 = 16)
        imem[6] = 32'h00528463;  // `beq x5, x5, 8` (Branch Flush → imem[8]'e atlamalı)
        imem[7] = 32'h06300313;  // `addi x6, x0, 99` (Flush ile iptal edilmeli!)
        imem[8] = 32'h00100313;  // `addi x6, x0, 1` (x6 = 1)
        imem[9] = 32'h00602223;  // `sw x6, 4(x0)` (dmem[1] = 1 olmalı; eğer 99 olursa flush bozuk demektir)

        #4 rst = 0;

        #50;

        $display("%d: ", dmem[0]);
        $display("%d: ", dmem[1]);

        $finish;
    end

    initial begin
        $monitor("t=%0t pc=%0d | ex_a=%h ex_b=%h ex_res=%h | fwdA=%b fwdB=%b | mw=%b mwd=%h",
                 $time, pc, dut.ex_a, dut.ex_b, dut.ex_alu_result, dut.fwd_a, dut.fwd_b, mem_write,
                 mem_wdata);
    end

endmodule
