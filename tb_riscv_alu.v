// =============================================================================
// Testbench : tb_riscv_alu.v
// Purpose   : Self-checking testbench for riscv_alu.
//             Covers all 10 ALU operations with directed test vectors.
// Simulator : Icarus Verilog (iverilog) or Vivado xsim
//
// Run with Icarus:
//   iverilog -o sim.out src/riscv_alu.v tb/tb_riscv_alu.v && vvp sim.out
// =============================================================================

`timescale 1ns/1ps

module tb_riscv_alu;

    // -------------------------------------------------------------------------
    // DUT ports
    // -------------------------------------------------------------------------
    reg  [31:0] operand_a;
    reg  [31:0] operand_b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] alu_result;
    wire        zero_flag;

    // Pass/fail counters
    integer pass_count = 0;
    integer fail_count = 0;

    // -------------------------------------------------------------------------
    // DUT instantiation
    // -------------------------------------------------------------------------
    riscv_alu u_dut (
        .operand_a  (operand_a),
        .operand_b  (operand_b),
        .alu_ctrl   (alu_ctrl),
        .alu_result (alu_result),
        .zero_flag  (zero_flag)
    );

    // -------------------------------------------------------------------------
    // Check task
    // -------------------------------------------------------------------------
    task check;
        input [31:0] expected;
        input [31:0] exp_zero;
        input [127:0] test_name;
    begin
        #1; // allow combinational settle
        if (alu_result === expected && zero_flag === exp_zero[0]) begin
            $display("[PASS] %s  result=%0d  zero=%b",
                     test_name, alu_result, zero_flag);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] %s  expected=%0d got=%0d  zero_exp=%b got=%b",
                     test_name, expected, alu_result,
                     exp_zero[0], zero_flag);
            fail_count = fail_count + 1;
        end
    end
    endtask

    // -------------------------------------------------------------------------
    // Stimulus
    // -------------------------------------------------------------------------
    initial begin
        $dumpfile("sim.vcd");
        $dumpvars(0, tb_riscv_alu);

        // ADD
        operand_a = 32'd15; operand_b = 32'd10; alu_ctrl = 4'b0000;
        check(32'd25, 0, "ADD 15+10");

        // ADD overflow (wraps)
        operand_a = 32'hFFFF_FFFF; operand_b = 32'd1; alu_ctrl = 4'b0000;
        check(32'd0, 1, "ADD overflow -> 0");

        // SUB
        operand_a = 32'd100; operand_b = 32'd40; alu_ctrl = 4'b0001;
        check(32'd60, 0, "SUB 100-40");

        // SUB equal -> zero flag
        operand_a = 32'd7; operand_b = 32'd7; alu_ctrl = 4'b0001;
        check(32'd0, 1, "SUB equal -> zero");

        // AND
        operand_a = 32'hFF00_FF00; operand_b = 32'hF0F0_F0F0; alu_ctrl = 4'b0010;
        check(32'hF000_F000, 0, "AND");

        // OR
        operand_a = 32'hAA00_0000; operand_b = 32'h0055_0000; alu_ctrl = 4'b0011;
        check(32'hFF55_0000, 0, "OR");

        // XOR
        operand_a = 32'hAAAA_AAAA; operand_b = 32'hAAAA_AAAA; alu_ctrl = 4'b0100;
        check(32'd0, 1, "XOR same -> zero");

        // SLL
        operand_a = 32'd1; operand_b = 32'd8; alu_ctrl = 4'b0101;
        check(32'd256, 0, "SLL 1<<8");

        // SRL
        operand_a = 32'h8000_0000; operand_b = 32'd1; alu_ctrl = 4'b0110;
        check(32'h4000_0000, 0, "SRL logical shift");

        // SRA (sign preserved)
        operand_a = 32'h8000_0000; operand_b = 32'd1; alu_ctrl = 4'b0111;
        check(32'hC000_0000, 0, "SRA arithmetic shift");

        // SLT signed: -1 < 1 -> 1
        operand_a = 32'hFFFF_FFFF; operand_b = 32'd1; alu_ctrl = 4'b1000;
        check(32'd1, 0, "SLT signed -1 < 1");

        // SLTU unsigned: big num > 1 -> 0
        operand_a = 32'hFFFF_FFFF; operand_b = 32'd1; alu_ctrl = 4'b1001;
        check(32'd0, 1, "SLTU unsigned 0xFFFFFFFF > 1");

        // Summary
        $display("========================================");
        $display("PASSED: %0d", pass_count);
        $display("FAILED: %0d", fail_count);
        if (fail_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");
        $display("========================================");

        $finish;
    end

endmodule
