// ============================================================================
// Module : alu                                   Owner : M3 (Execute)
// Spec   : Interface Specification v1.1, Section 5.1 and 6.3
//
//   alu_control_in   operation   alu_result_out
//   4'b0000          ADD         operand_a_in + operand_b_in
//   4'b0001          SUB         operand_a_in - operand_b_in
//   4'b0010          AND         operand_a_in & operand_b_in
//   4'b0011          OR          operand_a_in | operand_b_in
//   4'b0100          XOR         operand_a_in ^ operand_b_in
//   others           reserved    result forced to 0 (no latch, no X)
//
//   zero_out = 1 exactly when alu_result_out == 32'b0
//   (left unconnected in riscv_top: no branch support in this design)
//
// Purely combinational. Every branch of the case assigns `result`, so no
// latch is inferred (Section 12 coding rules).
// ============================================================================
module alu (
    input  [31:0] operand_a_in, operand_b_in,
    input  [3:0]  alu_control_in,
    output [31:0] alu_result_out,
    output        zero_out);

    reg [31:0] result;

    always @(*) begin
        case (alu_control_in)
            4'b0000: result = operand_a_in + operand_b_in;   // ADD (ADD, ADDI, LW/SW address)
            4'b0001: result = operand_a_in - operand_b_in;   // SUB
            4'b0010: result = operand_a_in & operand_b_in;   // AND
            4'b0011: result = operand_a_in | operand_b_in;   // OR
            4'b0100: result = operand_a_in ^ operand_b_in;   // XOR
            default: result = 32'b0;                         // reserved codes
        endcase
    end

    assign alu_result_out = result;
    assign zero_out       = (result == 32'b0);

endmodule
