module riscv_top (
    input clk,
    input rst,
    output [31:0] debug_pc_out,
    output [31:0] debug_writeback_data_out
);

    // Pipeline and forwarding signals declared before use
    wire [4:0] memwb_rd_out;
    wire [31:0] writeback_data_out;
    wire memwb_reg_write_en_out;
    wire [4:0] idex_rd_out;
    wire idex_mem_read_en_out;
    wire [4:0] exmem_rd_out;
    wire exmem_reg_write_en_out;
    wire exmem_mem_read_en_out;
    wire [31:0] exmem_alu_result_out;


    // =========================================================
    // FETCH
    // =========================================================

    wire [31:0] pc_out, next_pc_out, instruction_out;
    wire [31:0] ifid_pc_out, ifid_instruction_out;

    wire stall_out;
    wire fetch_write_en;

    assign fetch_write_en = ~stall_out;

    program_counter u_pc (
        .clk(clk),
        .rst(rst),
        .write_en_in(fetch_write_en),
        .next_pc_in(next_pc_out),
        .pc_out(pc_out)
    );

    pc_adder u_pc_adder (
        .pc_in(pc_out),
        .next_pc_out(next_pc_out)
    );

    instruction_memory u_imem (
        .pc_in(pc_out),
        .instruction_out(instruction_out)
    );

    if_id_register u_if_id (
        .clk(clk),
        .rst(rst),
        .write_en_in(fetch_write_en),
        .pc_in(pc_out),
        .instruction_in(instruction_out),
        .pc_out(ifid_pc_out),
        .instruction_out(ifid_instruction_out)
    );


    // =========================================================
    // DECODE
    // =========================================================

    wire [6:0] opcode_out, funct7_out;
    wire [4:0] rd_out, rs1_out, rs2_out;
    wire [2:0] funct3_out;

    wire [31:0] rs1_data_out;
    wire [31:0] rs2_data_out;
    wire [31:0] immediate_out;

    wire [3:0] ctl_alu_control_out;

    wire ctl_alu_src_sel_out;
    wire ctl_mem_read_en_out;
    wire ctl_mem_write_en_out;
    wire ctl_reg_write_en_out;
    wire ctl_mem_to_reg_sel_out;

    instruction_decoder u_decoder (
        .instruction_in(ifid_instruction_out),
        .opcode_out(opcode_out),
        .rd_out(rd_out),
        .rs1_out(rs1_out),
        .rs2_out(rs2_out),
        .funct3_out(funct3_out),
        .funct7_out(funct7_out)
    );

    register_file u_regfile (
        .clk(clk),
        .rst(rst),
        .rs1_addr_in(rs1_out),
        .rs2_addr_in(rs2_out),
        .rd_addr_in(memwb_rd_out),
        .rd_data_in(writeback_data_out),
        .reg_write_en_in(memwb_reg_write_en_out),
        .rs1_data_out(rs1_data_out),
        .rs2_data_out(rs2_data_out)
    );

    immediate_generator u_immgen (
        .instruction_in(ifid_instruction_out),
        .immediate_out(immediate_out)
    );

    control_unit u_control (
        .opcode_in(opcode_out),
        .funct3_in(funct3_out),
        .funct7_in(funct7_out),
        .alu_control_out(ctl_alu_control_out),
        .alu_src_sel_out(ctl_alu_src_sel_out),
        .mem_read_en_out(ctl_mem_read_en_out),
        .mem_write_en_out(ctl_mem_write_en_out),
        .reg_write_en_out(ctl_reg_write_en_out),
        .mem_to_reg_sel_out(ctl_mem_to_reg_sel_out)
    );


    // =========================================================
    // HAZARD DETECTION
    // =========================================================

    hazard_detection_unit u_hazard (
        .ifid_instruction_in(ifid_instruction_out),
        .idex_rd_in(idex_rd_out),
        .idex_mem_read_en_in(idex_mem_read_en_out),
        .stall_out(stall_out)
    );


    // =========================================================
    // ID/EX PIPELINE REGISTER
    // =========================================================

    wire [31:0] idex_rs1_data_out;
    wire [31:0] idex_rs2_data_out;
    wire [31:0] idex_immediate_out;

    wire [4:0] idex_rs1_addr_out;
    wire [4:0] idex_rs2_addr_out;

    wire [3:0] idex_alu_control_out;

    wire idex_alu_src_sel_out;
    wire idex_mem_write_en_out;
    wire idex_reg_write_en_out;
    wire idex_mem_to_reg_sel_out;

    id_ex_register u_id_ex (
        .clk(clk),
        .rst(rst),
        .bubble_in(stall_out),

        .rs1_data_in(rs1_data_out),
        .rs2_data_in(rs2_data_out),
        .immediate_in(immediate_out),

        .rs1_addr_in(rs1_out),
        .rs2_addr_in(rs2_out),
        .rd_in(rd_out),

        .alu_control_in(ctl_alu_control_out),

        .alu_src_sel_in(ctl_alu_src_sel_out),
        .mem_read_en_in(ctl_mem_read_en_out),
        .mem_write_en_in(ctl_mem_write_en_out),
        .reg_write_en_in(ctl_reg_write_en_out),
        .mem_to_reg_sel_in(ctl_mem_to_reg_sel_out),

        .rs1_data_out(idex_rs1_data_out),
        .rs2_data_out(idex_rs2_data_out),
        .immediate_out(idex_immediate_out),

        .rs1_addr_out(idex_rs1_addr_out),
        .rs2_addr_out(idex_rs2_addr_out),
        .rd_out(idex_rd_out),

        .alu_control_out(idex_alu_control_out),

        .alu_src_sel_out(idex_alu_src_sel_out),
        .mem_read_en_out(idex_mem_read_en_out),
        .mem_write_en_out(idex_mem_write_en_out),
        .reg_write_en_out(idex_reg_write_en_out),
        .mem_to_reg_sel_out(idex_mem_to_reg_sel_out)
    );


    // =========================================================
    // FORWARDING UNIT
    // =========================================================

    wire [1:0] forward_a;
    wire [1:0] forward_b;

    forwarding_unit u_forwarding (
        .idex_rs1(idex_rs1_addr_out),
        .idex_rs2(idex_rs2_addr_out),

        .exmem_rd(exmem_rd_out),
        .exmem_reg_write(exmem_reg_write_en_out),

        .memwb_rd(memwb_rd_out),
        .memwb_reg_write(memwb_reg_write_en_out),

        .forward_a(forward_a),
        .forward_b(forward_b)
    );


    // =========================================================
    // FORWARDING MUXES
    // =========================================================

    wire [31:0] forwarded_rs1;
    wire [31:0] forwarded_rs2;

    forwarding_mux u_forward_mux_a (
        .idex_data_in(idex_rs1_data_out),
        .exmem_data_in(exmem_alu_result_out),
        .memwb_data_in(writeback_data_out),
        .forward_sel_in(forward_a),
        .forward_data_out(forwarded_rs1)
    );

    forwarding_mux u_forward_mux_b (
        .idex_data_in(idex_rs2_data_out),
        .exmem_data_in(exmem_alu_result_out),
        .memwb_data_in(writeback_data_out),
        .forward_sel_in(forward_b),
        .forward_data_out(forwarded_rs2)
    );


    // =========================================================
    // EXECUTE
    // =========================================================

    wire [31:0] alu_operand_b_out;
    wire [31:0] alu_result_out;
    wire zero_out;

    // Preserve immediate selection after forwarding RS2.
    alu_input_select u_alu_src (
        .rs2_data_in(forwarded_rs2),
        .immediate_in(idex_immediate_out),
        .alu_src_sel_in(idex_alu_src_sel_out),
        .alu_operand_b_out(alu_operand_b_out)
    );

    alu u_alu (
        .operand_a_in(forwarded_rs1),
        .operand_b_in(alu_operand_b_out),
        .alu_control_in(idex_alu_control_out),
        .alu_result_out(alu_result_out),
        .zero_out(zero_out)
    );


    // =========================================================
    // EX/MEM PIPELINE REGISTER
    // =========================================================

    wire [31:0] exmem_store_data_out;


    wire exmem_mem_write_en_out;
    wire exmem_mem_to_reg_sel_out;

    ex_mem_register u_ex_mem (
        .clk(clk),
        .rst(rst),

        .alu_result_in(alu_result_out),

        // Forwarded RS2 is also used for store data.
        .store_data_in(forwarded_rs2),

        .rd_in(idex_rd_out),

        .mem_read_en_in(idex_mem_read_en_out),
        .mem_write_en_in(idex_mem_write_en_out),
        .reg_write_en_in(idex_reg_write_en_out),
        .mem_to_reg_sel_in(idex_mem_to_reg_sel_out),

        .alu_result_out(exmem_alu_result_out),
        .store_data_out(exmem_store_data_out),

        .rd_out(exmem_rd_out),

        .mem_read_en_out(exmem_mem_read_en_out),
        .mem_write_en_out(exmem_mem_write_en_out),
        .reg_write_en_out(exmem_reg_write_en_out),
        .mem_to_reg_sel_out(exmem_mem_to_reg_sel_out)
    );


    // =========================================================
    // MEMORY
    // =========================================================

    wire [31:0] read_data_out;

    data_memory u_dmem (
        .clk(clk),
        .addr_in(exmem_alu_result_out),
        .write_data_in(exmem_store_data_out),
        .mem_read_en_in(exmem_mem_read_en_out),
        .mem_write_en_in(exmem_mem_write_en_out),
        .read_data_out(read_data_out)
    );


    // =========================================================
    // MEM/WB PIPELINE REGISTER
    // =========================================================

    wire [31:0] memwb_alu_result_out;
    wire [31:0] memwb_mem_data_out;


    wire memwb_mem_to_reg_sel_out;

    mem_wb_register u_mem_wb (
        .clk(clk),
        .rst(rst),

        .alu_result_in(exmem_alu_result_out),
        .mem_data_in(read_data_out),
        .rd_in(exmem_rd_out),

        .reg_write_en_in(exmem_reg_write_en_out),
        .mem_to_reg_sel_in(exmem_mem_to_reg_sel_out),

        .alu_result_out(memwb_alu_result_out),
        .mem_data_out(memwb_mem_data_out),

        .rd_out(memwb_rd_out),

        .reg_write_en_out(memwb_reg_write_en_out),
        .mem_to_reg_sel_out(memwb_mem_to_reg_sel_out)
    );


    // =========================================================
    // WRITEBACK
    // =========================================================


    write_back_logic u_wb (
        .alu_result_in(memwb_alu_result_out),
        .mem_data_in(memwb_mem_data_out),
        .mem_to_reg_sel_in(memwb_mem_to_reg_sel_out),
        .writeback_data_out(writeback_data_out)
    );

    assign debug_pc_out = pc_out;
    assign debug_writeback_data_out = writeback_data_out;
endmodule
