module if_id(
    input  logic        clk,
    input  logic        reset_n,
    input  logic [31:0] pc_in,
    input  logic [31:0] instr_in,
    output logic [31:0] pc_out,
    output logic [31:0] instr_out
);

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            pc_out    <= 0;
            instr_out <= 0;
        end else begin
            pc_out    <= pc_in;
            instr_out <= instr_in;
        end
    end

endmodule



