// 2:1 mux: 0 -> ALU result (R-type/ADDI), 1 -> memory data (LW)
module write_back_logic (
    input  [31:0] alu_result_in, mem_data_in,
    input         mem_to_reg_sel_in,
    output [31:0] writeback_data_out);

    assign writeback_data_out = mem_to_reg_sel_in ? mem_data_in : alu_result_in;
endmodule
