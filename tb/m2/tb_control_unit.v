
module control_unit_tb;
    reg [6:0] opcode_in;
    reg [2:0] funct3_in;
    reg [6:0] funct7_in;
    wire [3:0] alu_control_out;
    wire alu_src_sel_out;
    wire mem_read_en_out;
    wire mem_write_en_out;
    wire reg_write_en_out;
    wire mem_to_reg_sel_out;

    control_unit DUT (
        .opcode_in(opcode_in),
        .funct3_in(funct3_in),
        .funct7_in(funct7_in),
        .alu_control_out(alu_control_out),
        .alu_src_sel_out(alu_src_sel_out),
        .mem_read_en_out(mem_read_en_out),
        .mem_write_en_out(mem_write_en_out),
        .reg_write_en_out(reg_write_en_out),
        .mem_to_reg_sel_out(mem_to_reg_sel_out)
    );

    task check_result;
        input [3:0] expected_alu_control;
        input expected_alu_src;
        input expected_mem_read;
        input expected_mem_write;
        input expected_reg_write;
        input expected_mem_to_reg;
        begin
            #10;if (alu_control_out == expected_alu_control &&
                alu_src_sel_out == expected_alu_src &&
                mem_read_en_out == expected_mem_read &&
                mem_write_en_out == expected_mem_write &&
                reg_write_en_out == expected_reg_write &&
                mem_to_reg_sel_out == expected_mem_to_reg
            )

                $display("PASS: opcode=%b funct3=%b funct7=%b",
                    opcode_in, funct3_in, funct7_in);

            else begin

                $display("FAIL: opcode=%b funct3=%b funct7=%b",
                    opcode_in, funct3_in, funct7_in);

                $display("Actual: ALU=%b ALUSrc=%b MemRead=%b MemWrite=%b RegWrite=%b MemToReg=%b",
                    alu_control_out,
                    alu_src_sel_out,
                    mem_read_en_out,
                    mem_write_en_out,
                    reg_write_en_out,
                    mem_to_reg_sel_out
                );

            end

        end

    endtask

    // TEST SEQUENCE

    initial begin
$dumpfile("sim/m2/control_unit.vcd");
$dumpvars(0, control_unit_tb);
        // R-TYPE: ADD
        opcode_in = 7'b0110011;
        funct3_in = 3'b000;
        funct7_in = 7'b0000000;

        check_result(4'b0000, 0, 0, 0, 1, 0);

        // R-TYPE: SUB
        opcode_in = 7'b0110011;
        funct3_in = 3'b000;
        funct7_in = 7'b0100000;

        check_result(4'b0001, 0, 0, 0, 1, 0);

        // R-TYPE: AND
        opcode_in = 7'b0110011;
        funct3_in = 3'b111;
        funct7_in = 7'b0000000;

        check_result(4'b0010, 0, 0, 0, 1, 0);

        // R-TYPE: OR
        opcode_in = 7'b0110011;
        funct3_in = 3'b110;
        funct7_in = 7'b0000000;

        check_result(4'b0011, 0, 0, 0, 1, 0);

        // R-TYPE: XOR
        opcode_in = 7'b0110011;
        funct3_in = 3'b100;
        funct7_in = 7'b0000000;

        check_result(4'b0100, 0, 0, 0, 1, 0);

        // I-TYPE: ADDI
        opcode_in = 7'b0010011;
        funct3_in = 3'b000;
        funct7_in = 7'b0000000;

        check_result(4'b0000, 1, 0, 0, 1, 0);

        // LOAD: LW
        opcode_in = 7'b0000011;
        funct3_in = 3'b010;
        funct7_in = 7'b0000000;

        check_result(4'b0000, 1, 1, 0, 1, 1);

        // STORE: SW
        opcode_in = 7'b0100011;
        funct3_in = 3'b010;
        funct7_in = 7'b0000000;

        check_result(4'b0000, 1, 0, 1, 0, 0);

  // INVALID R-TYPE FUNCTION
        opcode_in = 7'b0110011;
        funct3_in = 3'b001;
        funct7_in = 7'b0000000;

        check_result(4'b0000, 0, 0, 0, 0, 0);

        // INVALID ADDI FUNCTION
        opcode_in = 7'b0010011;
        funct3_in = 3'b111;
        funct7_in = 7'b0000000;

        check_result(4'b0000, 0, 0, 0, 0, 0);

        // UNSUPPORTED OPCODE
        opcode_in = 7'b1111111;
        funct3_in = 3'b000;
        funct7_in = 7'b0000000;

        check_result(4'b0000, 0, 0, 0, 0, 0);

        $display("CONTROL UNIT TESTING COMPLETE");
        $finish;
    end
endmodule