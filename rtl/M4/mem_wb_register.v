// mem_wb_register.v  -- M4, MEM/WB pipeline register
// Captures every field on rising clk; synchronous active-high reset clears to 0.
module mem_wb_register (
    input         clk, input rst,
    input  [31:0] alu_result_in, mem_data_in,
    input  [4:0]  rd_in,
    input         reg_write_en_in, mem_to_reg_sel_in,
    output reg [31:0] alu_result_out, mem_data_out,
    output reg [4:0]  rd_out,
    output reg        reg_write_en_out, mem_to_reg_sel_out);

    always @(posedge clk) begin
        if (rst) begin
            alu_result_out     <= 32'b0;
            mem_data_out       <= 32'b0;
            rd_out             <= 5'b0;
            reg_write_en_out   <= 1'b0;
            mem_to_reg_sel_out <= 1'b0;
        end else begin
            alu_result_out     <= alu_result_in;
            mem_data_out       <= mem_data_in;
            rd_out             <= rd_in;
            reg_write_en_out   <= reg_write_en_in;
            mem_to_reg_sel_out <= mem_to_reg_sel_in;
        end
    end
endmodule
