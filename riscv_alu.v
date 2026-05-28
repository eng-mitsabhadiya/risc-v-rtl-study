// =============================================================================
// Module  : riscv_alu.v
// Project : RISC-V RV32I ALU Study
// Author  : Mit Vinubhai Sabhadiya
// Purpose : Combinational ALU for RV32I integer instruction subset.
//           Supports ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU.
//           Based on study work from NIELIT internship (Jun-Aug 2025).
// =============================================================================

module riscv_alu (
    input  wire [31:0] operand_a,   // Source register RS1
    input  wire [31:0] operand_b,   // Source register RS2 or immediate
    input  wire [3:0]  alu_ctrl,    // ALU operation select
    output reg  [31:0] alu_result,  // Result
    output wire        zero_flag    // High when result == 0 (for BEQ/BNE)
);

    // -------------------------------------------------------------------------
    // ALU control encoding (matches typical RV32I decode logic)
    // -------------------------------------------------------------------------
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLL  = 4'b0101;   // Shift left  logical
    localparam ALU_SRL  = 4'b0110;   // Shift right logical
    localparam ALU_SRA  = 4'b0111;   // Shift right arithmetic
    localparam ALU_SLT  = 4'b1000;   // Set less than  (signed)
    localparam ALU_SLTU = 4'b1001;   // Set less than  (unsigned)

    assign zero_flag = (alu_result == 32'b0);

    always @(*) begin
        case (alu_ctrl)
            ALU_ADD  : alu_result = operand_a + operand_b;
            ALU_SUB  : alu_result = operand_a - operand_b;
            ALU_AND  : alu_result = operand_a & operand_b;
            ALU_OR   : alu_result = operand_a | operand_b;
            ALU_XOR  : alu_result = operand_a ^ operand_b;
            ALU_SLL  : alu_result = operand_a << operand_b[4:0];
            ALU_SRL  : alu_result = operand_a >> operand_b[4:0];
            ALU_SRA  : alu_result = $signed(operand_a) >>> operand_b[4:0];
            ALU_SLT  : alu_result = ($signed(operand_a) < $signed(operand_b))
                                     ? 32'd1 : 32'd0;
            ALU_SLTU : alu_result = (operand_a < operand_b)
                                     ? 32'd1 : 32'd0;
            default  : alu_result = 32'b0;
        end case
    end

endmodule
