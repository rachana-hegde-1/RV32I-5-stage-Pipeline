`timescale 1ns/1ps
module tb_decode_integration;
    reg clk;
    reg rst;
    reg [31:0] instruction_in;

    // Register File write interface
    reg [4:0] rd_addr_in;
    reg [31:0] rd_data_in;
    reg reg_write_en_in;

    // Instruction Decoder outputs
    wire [6:0] opcode_out;
    wire [4:0] rd_out;
    wire [2:0] funct3_out;
    wire [4:0] rs1_out;
    wire [4:0] rs2_out;
    wire [6:0] funct7_out;

    // Register File outputs
    wire [31:0] rs1_data_out;
    wire [31:0] rs2_data_out;

    // Immediate Generator output
    wire [31:0] immediate_out;

    // Control Unit outputs
    wire [3:0] alu_control_out;
    wire alu_src_sel_out;
    wire mem_read_en_out;
    wire mem_write_en_out;
    wire reg_write_en_out;
    wire mem_to_reg_sel_out;

    integer pass_count;
    integer fail_count;
  
    decode_stage dut (

        .clk(clk),
        .rst(rst),

        .instruction_in(instruction_in),

        .rd_addr_in(rd_addr_in),
        .rd_data_in(rd_data_in),
        .reg_write_en_in(reg_write_en_in),

        .opcode_out(opcode_out),
        .rd_out(rd_out),
        .funct3_out(funct3_out),
        .rs1_out(rs1_out),
        .rs2_out(rs2_out),
        .funct7_out(funct7_out),

        .rs1_data_out(rs1_data_out),
        .rs2_data_out(rs2_data_out),

        .immediate_out(immediate_out),

        .alu_control_out(alu_control_out),
        .alu_src_sel_out(alu_src_sel_out),
        .mem_read_en_out(mem_read_en_out),
        .mem_write_en_out(mem_write_en_out),
        .reg_write_en_out(reg_write_en_out),
        .mem_to_reg_sel_out(mem_to_reg_sel_out)

    );

    always #5 clk = ~clk;

    task check_instruction;
        input [31:0] instruction;
        input [31:0] expected_rs1_data;
        input [31:0] expected_rs2_data;
        input [31:0] expected_immediate;
        input [3:0] expected_alu_control;
        input expected_alu_src;
        input expected_mem_read;
        input expected_mem_write;
        input expected_reg_write;
        input expected_mem_to_reg;

        begin
            instruction_in = instruction;
            #1;

            if (
                opcode_out === instruction[6:0] &&
                rd_out === instruction[11:7] &&
                funct3_out === instruction[14:12] &&
                rs1_out === instruction[19:15] &&
                rs2_out === instruction[24:20] &&
                funct7_out === instruction[31:25] &&

                rs1_data_out === expected_rs1_data &&
                rs2_data_out === expected_rs2_data &&

                immediate_out === expected_immediate &&

                alu_control_out === expected_alu_control &&
                alu_src_sel_out === expected_alu_src &&
                mem_read_en_out === expected_mem_read &&
                mem_write_en_out === expected_mem_write &&
                reg_write_en_out === expected_reg_write &&
                mem_to_reg_sel_out === expected_mem_to_reg
            ) begin

                $display("PASS: instruction=%h", instruction);
                pass_count = pass_count + 1;

            end
            else begin
                $display("FAIL: instruction=%h", instruction);
                $display("  Register data: rs1=%h rs2=%h",
                         rs1_data_out, rs2_data_out);
                $display("  Immediate: expected=%h actual=%h",
                         expected_immediate, immediate_out);
                $display("  ALU control: expected=%b actual=%b",
                         expected_alu_control, alu_control_out);
                $display("  Control signals: ALUSrc=%b MemRead=%b MemWrite=%b RegWrite=%b MemToReg=%b",
                         alu_src_sel_out,
                         mem_read_en_out,
                         mem_write_en_out,
                         reg_write_en_out,
                         mem_to_reg_sel_out);

                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("sim/m2/decode_integration.vcd");
        $dumpvars(0, tb_decode_integration);
        clk = 0;
        rst = 1;

        instruction_in = 32'd0;

        rd_addr_in = 5'd0;
        rd_data_in = 32'd0;
        reg_write_en_in = 0;

        pass_count = 0;
        fail_count = 0;

        // REGISTER FILE INITIALIZATION
        @(posedge clk);
        #1;
        rst = 0;

        // Initialize x1 = 15
        @(negedge clk);
        rd_addr_in = 5'd1;
        rd_data_in = 32'd15;
        reg_write_en_in = 1;

        @(posedge clk);
        #1;

        // Initialize x2 = 10
        @(negedge clk);
        rd_addr_in = 5'd2;
        rd_data_in = 32'd10;

        @(posedge clk);
        #1;

        reg_write_en_in = 0;

        $display("REGISTER FILE INITIALIZATION COMPLETE");
        $display("x1 = 15, x2 = 10");

        // TEST 1: ADD
        // ADD x3, x1, x2
            check_instruction(
            32'h002081B3,
            32'd15, 32'd10,
            32'd0,
            4'b0000,
            1'b0, 1'b0, 1'b0, 1'b1, 1'b0
        );

        // TEST 2: SUB
        // SUB x4, x1, x2
        check_instruction(
            32'h40208233,
            32'd15, 32'd10,
            32'd0,
            4'b0001,
            1'b0, 1'b0, 1'b0, 1'b1, 1'b0
        );

        // TEST 3: AND
        // AND x5, x1, x2
        check_instruction(
            32'h0020F2B3,
            32'd15, 32'd10,
            32'd0,
            4'b0010,
            1'b0, 1'b0, 1'b0, 1'b1, 1'b0
        );

        // TEST 4: OR
        // OR x6, x1, x2
        check_instruction(
            32'h0020E333,
            32'd15, 32'd10,
            32'd0,
            4'b0011,
            1'b0, 1'b0, 1'b0, 1'b1, 1'b0
        );

        // TEST 5: XOR
        // XOR x7, x1, x2
        check_instruction(
            32'h0020C3B3,
            32'd15, 32'd10,
            32'd0,
            4'b0100,
            1'b0, 1'b0, 1'b0, 1'b1, 1'b0
        );

        // TEST 6: ADDI
        // ADDI x8, x1, -5
        check_instruction(
            32'hFFB08413,
            32'd15, 32'd0,
            32'hFFFFFFFB,
            4'b0000,
            1'b1, 1'b0, 1'b0, 1'b1, 1'b0
        );

        // TEST 7: LW
        // LW x9, 16(x1)
        check_instruction(
            32'h0100A483,
            32'd15, 32'd0,
            32'd16,
            4'b0000,
            1'b1, 1'b1, 1'b0, 1'b1, 1'b1
        );

        // TEST 8: SW
        // SW x2, 20(x1)
        check_instruction(
            32'h0020AA23,
            32'd15, 32'd10,
            32'd20,
            4'b0000,
            1'b1, 1'b0, 1'b1, 1'b0, 1'b0
        );

        // FINAL TEST SUMMARY
        $display("DECODE INTEGRATION TEST COMPLETE");
        $display("PASSED: %0d", pass_count);
        $display("FAILED: %0d", fail_count);
        $finish;
    end
endmodule