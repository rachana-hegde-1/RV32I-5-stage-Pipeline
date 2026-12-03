module decode_stage (
    input wire clk,
    input wire rst,
    input wire [31:0] instruction_in,
    input wire wb_reg_write_en_in,
    input wire [4:0] wb_rd_addr_in,
    input wire [31:0] wb_rd_data_in,
    output wire [6:0] opcode_out,
    output wire [4:0] rd_out,
    output wire [2:0] funct3_out,
    output wire [4:0] rs1_out,
    output wire [4:0] rs2_out,
    output wire [6:0] funct7_out,
    output wire [31:0] rs1_data_out,
    output wire [31:0] rs2_data_out,
    output wire [31:0] immediate_out,
    output wire reg_write_en_out,
    output wire alu_src_out,
    output wire [1:0] alu_op_out,
    output wire mem_read_en_out,
    output wire mem_write_en_out,
    output wire mem_to_reg_out
);
    instruction_decoder ID (
        .instruction_in(instruction_in),
        .opcode_out(opcode_out),
        .rd_out(rd_out),
        .funct3_out(funct3_out),
        .rs1_out(rs1_out),
        .rs2_out(rs2_out),
        .funct7_out(funct7_out)
    );

    register_file RF (
        .clk(clk),
        .rst(rst),
        .rs1_addr_in(rs1_out),
        .rs2_addr_in(rs2_out),
        .rd_addr_in(wb_rd_addr_in),
        .rd_data_in(wb_rd_data_in),
        .reg_write_en_in(wb_reg_write_en_in),
        .rs1_data_out(rs1_data_out),
        .rs2_data_out(rs2_data_out)
    );

    immediate_generator IMM (
        .instruction_in(instruction_in),
        .opcode_in(opcode_out),
        .immediate_out(immediate_out)
    );

    control_unit CU (
        .opcode_in(opcode_out),
        .reg_write_en_out(reg_write_en_out),
        .alu_src_out(alu_src_out),
        .alu_op_out(alu_op_out),
        .mem_read_en_out(mem_read_en_out),
        .mem_write_en_out(mem_write_en_out),
        .mem_to_reg_out(mem_to_reg_out)
    );
endmodule
