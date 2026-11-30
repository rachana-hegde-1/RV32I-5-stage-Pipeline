// ============================================================================
// Module : alu_input_select                      Owner : M3 (Execute)
// Spec   : Interface Specification v1.1, Section 5.2 and 6.3
//
//   alu_src_sel_in = 0 : alu_operand_b_out = rs2_data_in   (R-type)
//   alu_src_sel_in = 1 : alu_operand_b_out = immediate_in  (ADDI, LW, SW)
//
// Operand A needs no mux: ID/EX.rs1_data_out goes straight to ALU.operand_a_in.
// Purely combinational 2:1 mux.
// ============================================================================
module alu_input_select (
    input  [31:0] rs2_data_in, immediate_in,
    input         alu_src_sel_in,
    output [31:0] alu_operand_b_out);

    assign alu_operand_b_out = alu_src_sel_in ? immediate_in : rs2_data_in;

endmodule
