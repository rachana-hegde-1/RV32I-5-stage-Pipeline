// ============================================================================
// Module : ex_mem_register                       Owner : M3 (Execute)
// Spec   : Interface Specification v1.1, Section 6.3 (EX/MEM field table)
//
// Pipeline register between Execute and Memory.
// Carries: ALU result (data-memory address / ALU value), store data (rs2 value
// for SW, taken from ID/EX.rs2_data_out, NOT from the ALU input mux), rd, and
// the MEM/WB control bits.
// Rising clk edge, active-high synchronous reset clears every field to 0.
// Note: mem_write_en cleared by reset guarantees the data memory is not written
// by a reset bubble.
// ============================================================================
module ex_mem_register (
    input         clk, input rst,
    input  [31:0] alu_result_in, store_data_in,
    input  [4:0]  rd_in,
    input         mem_read_en_in, mem_write_en_in,
                  reg_write_en_in, mem_to_reg_sel_in,
    output reg [31:0] alu_result_out, store_data_out,
    output reg [4:0]  rd_out,
    output reg        mem_read_en_out, mem_write_en_out,
                      reg_write_en_out, mem_to_reg_sel_out);

    always @(posedge clk) begin
        if (rst) begin
            alu_result_out     <= 32'b0;
            store_data_out     <= 32'b0;
            rd_out             <= 5'b0;
            mem_read_en_out    <= 1'b0;
            mem_write_en_out   <= 1'b0;
            reg_write_en_out   <= 1'b0;
            mem_to_reg_sel_out <= 1'b0;
        end else begin
            alu_result_out     <= alu_result_in;
            store_data_out     <= store_data_in;
            rd_out             <= rd_in;
            mem_read_en_out    <= mem_read_en_in;
            mem_write_en_out   <= mem_write_en_in;
            reg_write_en_out   <= reg_write_en_in;
            mem_to_reg_sel_out <= mem_to_reg_sel_in;
        end
    end

endmodule
