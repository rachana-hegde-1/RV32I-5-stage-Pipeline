module id_ex_register (
    input         clk,
    input         rst,
    input         bubble_in,

    input  [31:0] rs1_data_in,
    input  [31:0] rs2_data_in,
    input  [31:0] immediate_in,

    input  [4:0]  rs1_addr_in,
    input  [4:0]  rs2_addr_in,
    input  [4:0]  rd_in,

    input  [3:0]  alu_control_in,

    input         alu_src_sel_in,
    input         mem_read_en_in,
    input         mem_write_en_in,
    input         reg_write_en_in,
    input         mem_to_reg_sel_in,

    output reg [31:0] rs1_data_out,
    output reg [31:0] rs2_data_out,
    output reg [31:0] immediate_out,

    output reg [4:0] rs1_addr_out,
    output reg [4:0] rs2_addr_out,
    output reg [4:0] rd_out,

    output reg [3:0] alu_control_out,

    output reg alu_src_sel_out,
    output reg mem_read_en_out,
    output reg mem_write_en_out,
    output reg reg_write_en_out,
    output reg mem_to_reg_sel_out
);

    always @(posedge clk) begin
        if (rst || bubble_in) begin
            rs1_data_out       <= 32'b0;
            rs2_data_out       <= 32'b0;
            immediate_out      <= 32'b0;

            rs1_addr_out       <= 5'b0;
            rs2_addr_out       <= 5'b0;
            rd_out             <= 5'b0;

            alu_control_out    <= 4'b0;

            alu_src_sel_out    <= 1'b0;
            mem_read_en_out    <= 1'b0;
            mem_write_en_out   <= 1'b0;
            reg_write_en_out   <= 1'b0;
            mem_to_reg_sel_out <= 1'b0;
        end
        else begin
            rs1_data_out       <= rs1_data_in;
            rs2_data_out       <= rs2_data_in;
            immediate_out      <= immediate_in;

            rs1_addr_out       <= rs1_addr_in;
            rs2_addr_out       <= rs2_addr_in;
            rd_out             <= rd_in;

            alu_control_out    <= alu_control_in;

            alu_src_sel_out    <= alu_src_sel_in;
            mem_read_en_out    <= mem_read_en_in;
            mem_write_en_out   <= mem_write_en_in;
            reg_write_en_out   <= reg_write_en_in;
            mem_to_reg_sel_out <= mem_to_reg_sel_in;
        end
    end

endmodule
