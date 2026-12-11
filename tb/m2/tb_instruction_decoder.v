`timescale 1ns/1ps
module tb_instruction_decoder_tb;

    reg [31:0] instruction_in;

    wire [6:0] opcode_out;
    wire [4:0] rd_out;
    wire [2:0] funct3_out;
    wire [4:0] rs1_out;
    wire [4:0] rs2_out;
    wire [6:0] funct7_out;

    integer passed;
    integer failed;

    instruction_decoder DUT (
        .instruction_in(instruction_in),
        .opcode_out(opcode_out),
        .rd_out(rd_out),
        .funct3_out(funct3_out),
        .rs1_out(rs1_out),
        .rs2_out(rs2_out),
        .funct7_out(funct7_out)
    );

    initial begin

        $dumpfile("sim/m2/instruction_decoder.vcd");
        $dumpvars(0, tb_instruction_decoder_tb);

        passed = 0;
        failed = 0;
        instruction_in = 32'b0;

        // TEST 1: ADD x5, x1, x2
        instruction_in = 32'h002082B3;
        #10;

        if (opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b000 &&
            funct7_out == 7'b0000000) begin
            $display("PASS: ADD");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: ADD");
            failed = failed + 1;
        end

        // TEST 2: SUB x5, x1, x2
        instruction_in = 32'h402082B3;
        #10;

        if (opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b000 &&
            funct7_out == 7'b0100000) begin
            $display("PASS: SUB");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: SUB");
            failed = failed + 1;
        end

        // TEST 3: ADDI x5, x1, 10
        instruction_in = 32'h00A08293;
        #10;

        if (opcode_out == 7'b0010011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd10 &&
            funct3_out == 3'b000 &&
            funct7_out == 7'b0000000) begin
            $display("PASS: ADDI");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: ADDI");
            failed = failed + 1;
        end

        // TEST 4: AND x5, x1, x2
        instruction_in = 32'h0020F2B3;
        #10;

        if (opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b111 &&
            funct7_out == 7'b0000000) begin
            $display("PASS: AND");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: AND");
            failed = failed + 1;
        end

        // TEST 5: OR x5, x1, x2
        instruction_in = 32'h0020E2B3;
        #10;

        if (opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b110 &&
            funct7_out == 7'b0000000) begin
            $display("PASS: OR");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: OR");
            failed = failed + 1;
        end

        // TEST 6: XOR x5, x1, x2
        instruction_in = 32'h0020C2B3;
        #10;

        if (opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b100 &&
            funct7_out == 7'b0000000) begin
            $display("PASS: XOR");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: XOR");
            failed = failed + 1;
        end

        // TEST 7: LW x5, 12(x1)
        instruction_in = 32'h00C0A283;
        #10;

        if (opcode_out == 7'b0000011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd12 &&
            funct3_out == 3'b010 &&
            funct7_out == 7'b0000000) begin
            $display("PASS: LW");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: LW");
            failed = failed + 1;
        end

        // TEST 8: SW x2, 12(x1)
        instruction_in = 32'h0020A623;
        #10;

        if (opcode_out == 7'b0100011 &&
            rd_out == 5'd12 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b010 &&
            funct7_out == 7'b0000000) begin
            $display("PASS: SW");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: SW");
            failed = failed + 1;
        end
        $display("INSTRUCTION DECODER TEST COMPLETE");
        $display("PASSED: %0d", passed);
        $display("FAILED: %0d", failed);
        $finish;
    end

endmodule