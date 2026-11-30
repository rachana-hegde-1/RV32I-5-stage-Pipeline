module tb_immediate_generator;
    reg [31:0] instruction_in;
    reg [6:0] opcode_in;
    wire [31:0] immediate_out;
    immediate_generator DUT (
        .instruction_in(instruction_in),
        .opcode_in(opcode_in),
        .immediate_out(immediate_out)
    );
    initial begin
        // TEST 1: ADDI x5, x1, 10
        instruction_in = 32'h00A08293;
        opcode_in = 7'b0010011;#10;
        if (immediate_out == 32'd10)
            $display("PASS: ADDI POSITIVE IMMEDIATE");
        else
            $display("FAIL: ADDI POSITIVE IMMEDIATE");

        // TEST 2: ADDI x5, x1, -5
         instruction_in = 32'hFFB08293;
        opcode_in = 7'b0010011;#10;
        if (immediate_out == 32'hFFFFFFFB)
            $display("PASS: ADDI NEGATIVE IMMEDIATE");
        else
            $display("FAIL: ADDI NEGATIVE IMMEDIATE");

        // TEST 3: LW x5, 12(x1)
        instruction_in = 32'h00C0A283;
        opcode_in = 7'b0000011; #10;
        if (immediate_out == 32'd12)
            $display("PASS: LW IMMEDIATE");
        else
            $display("FAIL: LW IMMEDIATE");

        // TEST 4: SW x2, 12(x1)
          instruction_in = 32'h0020A623;
        opcode_in = 7'b0100011; #10;
        if (immediate_out == 32'd12)
            $display("PASS: SW POSITIVE IMMEDIATE");
        else
            $display("FAIL: SW POSITIVE IMMEDIATE");

        // TEST 5: SW WITH NEGATIVE IMMEDIATE
        instruction_in = 32'hFE20AEA3;
        opcode_in = 7'b0100011; #10;
        if (immediate_out == 32'hFFFFFFFD)
            $display("PASS: SW NEGATIVE IMMEDIATE");
        else
            $display("FAIL: SW NEGATIVE IMMEDIATE");

        // TEST 6: UNSUPPORTED OPCODE
        instruction_in = 32'h00000033;
        opcode_in = 7'b0110011;#10;
        if (immediate_out == 32'd0)
            $display("PASS: UNSUPPORTED OPCODE");
        else
            $display("FAIL: UNSUPPORTED OPCODE");
        $finish;
    end
endmodule