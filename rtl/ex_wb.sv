module ex_wb(
    input  logic        clk,
    input  logic        reset_n,
    input  logic [31:0] alu_res,
    input  logic [4:0]  rd,
    output logic [31:0] wb_data,
    output logic [4:0]  wb_rd
);

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            wb_data <= 0;
            wb_rd   <= 0;
        end else begin
            wb_data <= alu_res;
            wb_rd   <= rd;
        end
    end

endmodule

