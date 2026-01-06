`timescale 1ns/1ps

module cpu_top (
    input logic clk,
    input logic reset_n
);

    // -----------------------------
    // Program Counter & Instruction
    // -----------------------------
    logic [31:0] pc;
    logic [31:0] instr;

    // -----------------------------
    // Decoder Signals
    // -----------------------------
    logic reg_write;
    logic mem_read;
    logic mem_write;
    logic alu_src;
    logic branch;
    logic branch_ne;

    // -----------------------------
    // Branch / Jump
    // -----------------------------
    logic take_branch;
    logic [31:0] branch_imm;
    logic [31:0] jalr_imm;

    // -----------------------------
    // Register File
    // -----------------------------
    logic [4:0] rs1, rs2, rd;
    logic [31:0] rdata1, rdata2, wdata;

    // Dummy assignments for demo (replace with real instruction decode)
    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign rd  = instr[11:7];
    assign wdata = 32'hdeadbeef;  // placeholder write data

    // -----------------------------
    // Instruction Memory (simple example)
    // -----------------------------
    logic [31:0] imem [0:255];
    initial begin
        imem[0] = 32'h00200093; // example instructions
        imem[1] = 32'h00300113;
        imem[2] = 32'h00008067; // JALR
    end
    assign instr = imem[pc[7:0]];

    // -----------------------------
    // Register File Instantiation
    // -----------------------------
    regfile regfile_inst (
        .clk(clk),
        .we(reg_write),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wdata),
        .rd1(rdata1),
        .rd2(rdata2)
    );

    // -----------------------------
    // Decoder Instantiation
    // -----------------------------
    decoder dec (
        .instr(instr),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .branch(branch),
        .branch_ne(branch_ne)
    );

    // -----------------------------
    // Branch / JAL Logic
    // -----------------------------
    always_comb begin
        take_branch = 0;
        branch_imm  = 0;
        jalr_imm    = 0;

        // BEQ / BNE
        if (branch && rdata1 == rdata2)
            take_branch = 1;
        if (branch_ne && rdata1 != rdata2)
            take_branch = 1;

        // JAL / JALR (simplified)
        if (instr[6:0] == 7'b1101111) begin // JAL
            take_branch = 1;
            branch_imm  = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
        end
        if (instr[6:0] == 7'b1100111) begin // JALR
            take_branch = 1;
            jalr_imm    = {{20{instr[31]}}, instr[31:20]};
        end
    end

    // -----------------------------
    // Program Counter Update
    // -----------------------------
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            pc <= 0;
        else if (take_branch)
            pc <= pc + branch_imm;
        else
            pc <= pc + 4;
    end

endmodule

