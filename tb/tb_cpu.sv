`timescale 1ns/1ps

module tb_cpu;

    logic clk;
    logic reset_n;
    int error_count = 0;

    // Clock: 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

    // DUT
    cpu_top dut (
        .clk(clk),
        .reset_n(reset_n)
    );

    // -----------------------------
    // Waveform dump
    // -----------------------------
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_cpu);

        $display("time  pc        instr     branch branch_ne take_branch rdata1 rdata2 branch_imm jalr_imm");
        $monitor("%0t  %h %h   %b     %b        %b         %h    %h    %0d    %0d",
                 $time,
                 dut.pc,
                 dut.instr,
                 dut.branch,
                 dut.branch_ne,
                 dut.take_branch,
                 dut.rdata1,
                 dut.rdata2,
                 dut.branch_imm,
                 dut.jalr_imm);
    end

    // Reset
    initial begin
        reset_n = 0;
        #20;
        reset_n = 1;
        $display("[%0t] INFO: Reset deasserted", $time);
    end

    // -----------------------------
    // Decode Assertion
    // -----------------------------
    always @(posedge clk) begin
        if (reset_n) begin
            if (dut.instr[6:0] == 7'b0110011) begin
                assert(dut.reg_write == 1)
                else begin
                    $display("[%0t] Decode error: reg_write not set for R-type", $time);
                    error_count++;
                    $fatal(1, "DECODE ASSERTION FAILED");
                end
            end
        end
    end

    // -----------------------------
    // Branch Assertions Phase 3A
    // -----------------------------
    always @(posedge clk) begin
        if (reset_n) begin
            if (dut.branch && dut.rdata1 == dut.rdata2) begin
                assert(dut.take_branch == 1)
                else begin
                    $display("[%0t] BEQ DECISION ERROR", $time);
                    error_count++;
                    $fatal(1, "BEQ ASSERTION FAILED");
                end
            end
            if (dut.branch_ne && dut.rdata1 != dut.rdata2) begin
                assert(dut.take_branch == 1)
                else begin
                    $display("[%0t] BNE DECISION ERROR", $time);
                    error_count++;
                    $fatal(1, "BNE ASSERTION FAILED");
                end
            end
        end
    end

    // -----------------------------
    // JAL / JALR Assertions Phase 3B
    // -----------------------------
    always @(posedge clk) begin
        if (reset_n) begin
            if (dut.instr[6:0] == 7'b1101111) begin // JAL
                assert(dut.take_branch == 1)
                else begin
                    $display("[%0t] JAL DECISION ERROR", $time);
                    error_count++;
                    $fatal(1, "JAL ASSERTION FAILED");
                end
            end
            if (dut.instr[6:0] == 7'b1100111) begin // JALR
                assert(dut.take_branch == 1)
                else begin
                    $display("[%0t] JALR DECISION ERROR", $time);
                    error_count++;
                    $fatal(1, "JALR ASSERTION FAILED");
                end
            end
        end
    end

    // -----------------------------
    // Test End
    // -----------------------------
    initial begin
        #1000;

        if (error_count == 0) begin
            $display("================================");
            $display("TEST PASSED");
            $display("================================");
            $finish;
        end
        else begin
            $display("================================");
            $display("TEST FAILED: %0d errors", error_count);
            $display("================================");
            $fatal(1);
        end
    end

endmodule


