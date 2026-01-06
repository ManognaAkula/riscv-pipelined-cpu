module id_ex(
    input  logic        clk,
    input  logic        reset_n,
    input  logic [31:0] rs1_val,
    input  logic [31:0] rs2_val,
    input  logic [4:0]  rd,
    input  logic [2:0]  alu_op,
    output logic [31:0] a,
    output logic [31:0] b,
    output logic [4:0]  rd_out,
    output logic [2:0]  alu_op_out
);

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            a <= 0; b <= 0; rd_out <= 0; alu_op_out <= 0;
        end else begin
            a <= rs1_val;
            b <= rs2_val;
            rd_out <= rd;
            alu_op_out <= alu_op;
        end
    end

endmodule
