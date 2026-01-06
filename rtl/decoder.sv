`timescale 1ns/1ps

module decoder (
    input  logic [31:0] instr,

    output logic        reg_write,
    output logic        mem_read,
    output logic        mem_write,
    output logic        alu_src,
    output logic        branch,
    output logic        branch_ne,
    output logic        jal,
    output logic        jalr
);

  logic [6:0] opcode;
  logic [2:0] funct3;

  assign opcode = instr[6:0];
  assign funct3 = instr[14:12];

  always_comb begin
      // defaults
      reg_write = 0;
      mem_read  = 0;
      mem_write = 0;
      alu_src   = 0;
      branch    = 0;
      branch_ne = 0;
      jal       = 0;
      jalr      = 0;

      case (opcode)
          // R-type
          7'b0110011: reg_write = 1;

          // I-type
          7'b0010011: begin
              reg_write = 1;
              alu_src   = 1;
          end

          // BRANCH
          7'b1100011: begin
              case (funct3)
                  3'b000: branch    = 1; // BEQ
                  3'b001: branch_ne = 1; // BNE
              endcase
          end

          // JAL
          7'b1101111: jal = 1;

          // JALR
          7'b1100111: jalr = 1;

      endcase
  end

endmodule

