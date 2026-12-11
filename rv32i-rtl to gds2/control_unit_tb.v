module tb_control_unit;
    reg [6:0] opcode_in;
    wire reg_write_en_out;
    wire alu_src_out;
    wire [1:0] alu_op_out;
    wire mem_read_en_out;
    wire mem_write_en_out;
    wire mem_to_reg_out; 

    control_unit DUT (
        .opcode_in(opcode_in),
        .reg_write_en_out(reg_write_en_out),
        .alu_src_out(alu_src_out),
        .alu_op_out(alu_op_out),
        .mem_read_en_out(mem_read_en_out),
        .mem_write_en_out(mem_write_en_out),
        .mem_to_reg_out(mem_to_reg_out)
    );

    task check_control_signals;
        input expected_reg_write;
        input expected_alu_src;
        input [1:0] expected_alu_op;
        input expected_mem_read;
        input expected_mem_write;
        input expected_mem_to_reg;
        begin
        #10;
            if (
                reg_write_en_out == expected_reg_write &&
                alu_src_out == expected_alu_src &&
                alu_op_out == expected_alu_op &&
                mem_read_en_out == expected_mem_read &&
                mem_write_en_out == expected_mem_write &&
                mem_to_reg_out == expected_mem_to_reg
            )
                $display("PASS: OPCODE = %b", opcode_in);
            else begin
                $display("FAIL: OPCODE = %b", opcode_in);
                $display("Actual: RegWrite=%b ALUSrc=%b ALUOp=%b MemRead=%b MemWrite=%b MemToReg=%b",
                    reg_write_en_out,
                    alu_src_out,
                    alu_op_out,
                    mem_read_en_out,
                    mem_write_en_out,
                    mem_to_reg_out
                );
            end
        end
    endtask

    initial begin
        // R-TYPE: ADD, SUB, AND, OR, XOR
        opcode_in = 7'b0110011;
        check_control_signals(
            1'b1, 1'b0, 2'b10,
            1'b0, 1'b0, 1'b0
        );

        // I-TYPE: ADDI
        opcode_in = 7'b0010011;
        check_control_signals(
            1'b1, 1'b1, 2'b00,
            1'b0, 1'b0, 1'b0
        );

        // LOAD: LW
        opcode_in = 7'b0000011;
        check_control_signals(
            1'b1, 1'b1, 2'b00,
            1'b1, 1'b0, 1'b1
        );

        // STORE: SW
        opcode_in = 7'b0100011;
        check_control_signals(
            1'b0, 1'b1, 2'b00,
            1'b0, 1'b1, 1'b0
        );

        // UNSUPPORTED OPCODE
        opcode_in = 7'b1111111;
        check_control_signals(
            1'b0, 1'b0, 2'b00,
            1'b0, 1'b0, 1'b0
        );
        $finish;
    end
endmodule