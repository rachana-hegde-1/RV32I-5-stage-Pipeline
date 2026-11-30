
`timescale 1ns/1ps

module tb_instruction_decoder_tb;
    reg [31:0] instruction_in;  // Testbench input
    wire [6:0] opcode_out; // Decoder outputs
    wire [4:0] rd_out; // Decoder outputs
    wire [2:0] funct3_out; // Decoder outputs
    wire [4:0] rs1_out; // Decoder outputs
    wire [4:0] rs2_out; // Decoder outputs
    wire [6:0] funct7_out; // Decoder outputs

    instruction_decoder DUT (
        .instruction_in(instruction_in),
        .opcode_out(opcode_out),
        .rd_out(rd_out),
        .funct3_out(funct3_out),
        .rs1_out(rs1_out),
        .rs2_out(rs2_out),
        .funct7_out(funct7_out)
    );    // Instantiate Instruction Decoder


    initial begin
      
        // TEST 1: ADD x5, x1, x2
        instruction_in = 32'h002082B3;
        #10;

        if (opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b000 &&
            funct7_out == 7'b0000000)
            $display("PASS: ADD");
        else
            $display("FAIL: ADD");

        // TEST 2: SUB x5, x1, x2
        instruction_in = 32'h402082B3;
        #10;

        if (opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b000 &&
            funct7_out == 7'b0100000)
            $display("PASS: SUB");
        else
            $display("FAIL: SUB");

        // TEST 3: ADDI x5, x1, 10
        instruction_in = 32'h00A08293;
        #10;

        if (opcode_out == 7'b0010011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            funct3_out == 3'b000)
            $display("PASS: ADDI");

        else
            $display("FAIL: ADDI");


        // TEST 4: AND x5, x1, x2
        instruction_in = 32'h0020F2B3;
        #10;

        if (opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b111 &&
            funct7_out == 7'b0000000)
            $display("PASS: AND");

        else
            $display("FAIL: AND");


        // TEST 5: OR x5, x1, x2
        instruction_in = 32'h0020E2B3;
        #10;

        if (opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b110 &&
            funct7_out == 7'b0000000)
            $display("PASS: OR");

        else
            $display("FAIL: OR");


        // TEST 6: XOR x5, x1, x2
        instruction_in = 32'h0020C2B3;
        #10;

        if (opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b100 &&
            funct7_out == 7'b0000000)
            $display("PASS: XOR");

        else
            $display("FAIL: XOR");


        // TEST 7: LW x5, 12(x1)
        instruction_in = 32'h00C0A283;
        #10;

        if (opcode_out == 7'b0000011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            funct3_out == 3'b010)
            $display("PASS: LW");

        else
            $display("FAIL: LW");


        // TEST 8: SW x2, 12(x1)
        instruction_in = 32'h0020A623;
        #10;

        if (opcode_out == 7'b0100011 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            funct3_out == 3'b010)
            $display("PASS: SW");

        else
            $display("FAIL: SW");


        $display("INSTRUCTION DECODER TEST RUN COMPLETE");
        $finish;

    end

endmodule