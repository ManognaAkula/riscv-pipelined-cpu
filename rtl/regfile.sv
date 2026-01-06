`timescale 1ns/1ps

module regfile (
    input  logic clk,
    input  logic we,            // write enable
    input  logic [4:0] rs1,     // read address 1
    input  logic [4:0] rs2,     // read address 2
    input  logic [4:0] rd,      // write address
    input  logic [31:0] wd,     // write data
    output logic [31:0] rd1,    // read data 1
    output logic [31:0] rd2     // read data 2
);

  logic [31:0] regs [0:31];

  assign rd1 = regs[rs1];
  assign rd2 = regs[rs2];

  always_ff @(posedge clk) begin
      if (we && rd != 0)  // x0 is always 0
          regs[rd] <= wd;
  end

endmodule


