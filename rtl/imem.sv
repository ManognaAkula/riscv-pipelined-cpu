`timescale 1ns/1ps

module imem (
  input  logic [31:0] addr,
  output logic [31:0] data
);

  logic [31:0] mem [0:15];

  initial begin
    // BEQ x1, x2, +8
    mem[0] = 32'h00208663;
    mem[1] = 32'h00000013; // NOP
    mem[2] = 32'h00000013; // NOP
  end

  assign data = mem[addr[5:2]];

endmodule


