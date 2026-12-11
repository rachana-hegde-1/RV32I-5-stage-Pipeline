module decode_stage (
    input wire clk,
    input wire rst,

    input wire [31:0] instruction_in,

    input wire [4:0] rd_addr_in,
    input wire [31:0] rd_data_in,
    input wire reg_write_en_in,

    output wire [6:0] opcode_out,
    output wire [4:0] rd_out,
    output wire [2:0] funct3_out,
    output wire [4:0] rs1_out,
    output wire [4:0] rs2_out,
    output wire [6:0] funct7_out,

    output wire [31:0] rs1_data_out,
    output wire [31:0] rs2_data_out,

    output wire [31:0] immediate_out,

    output wire [3:0] alu_control_out,
    output wire alu_src_sel_out,
    output wire mem_read_en_out,
    output wire mem_write_en_out,
    output wire reg_write_en_out,
    output wire mem_to_reg_sel_out

);

    instruction_decoder u_decoder (
        .instruction_in(instruction_in),
        .opcode_out(opcode_out),
        .rd_out(rd_out),
        .funct3_out(funct3_out),
        .rs1_out(rs1_out),
        .rs2_out(rs2_out),
        .funct7_out(funct7_out)
    );

    register_file u_regfile (
        .clk(clk),
        .rst(rst),
        .rs1_addr_in(rs1_out),
        .rs2_addr_in(rs2_out),
        .rd_addr_in(rd_addr_in),
        .rd_data_in(rd_data_in),
        .reg_write_en_in(reg_write_en_in),
        .rs1_data_out(rs1_data_out),
        .rs2_data_out(rs2_data_out)
    );

    immediate_generator u_immgen (
        .instruction_in(instruction_in),
        .immediate_out(immediate_out)
    );

    control_unit u_control (
        .opcode_in(opcode_out),
        .funct3_in(funct3_out),
        .funct7_in(funct7_out),
        .alu_control_out(alu_control_out),
        .alu_src_sel_out(alu_src_sel_out),
        .mem_read_en_out(mem_read_en_out),
        .mem_write_en_out(mem_write_en_out),
        .reg_write_en_out(reg_write_en_out),
        .mem_to_reg_sel_out(mem_to_reg_sel_out)
    );
endmodule