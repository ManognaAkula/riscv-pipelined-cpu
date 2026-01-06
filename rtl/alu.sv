module alu(
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [2:0]  alu_op,
    output logic [31:0] result
);

    always_comb begin
        case (alu_op)
            3'b000: result = a + b; // ADD
            3'b001: result = a - b; // SUB
            default: result = 32'b0;
        endcase
    end

endmodule

