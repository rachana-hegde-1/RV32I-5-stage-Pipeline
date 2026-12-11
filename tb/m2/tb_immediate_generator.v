`timescale 1ns/1ps
module immediate_generator_tb;
    reg [31:0] instruction_in;
    wire [31:0] immediate_out;

    immediate_generator uut (
        .instruction_in(instruction_in),
        .immediate_out(immediate_out)
    );

    task check_immediate;
        input [31:0] instruction;
        input [31:0] expected;
        begin
            instruction_in = instruction;
            #10;

            if (immediate_out === expected)
                $display("PASS: instruction=%h immediate=%h",
                         instruction_in, immediate_out);
            else begin
                $display("FAIL: instruction=%h expected=%h actual=%h",
                         instruction_in, expected, immediate_out);
                $stop;
            end
        end
    endtask

    initial begin

        $dumpfile("sim/m2/immediate_generator.vcd");
        $dumpvars(0, immediate_generator_tb);
        // ADDI: positive immediate (+10)
        // opcode = 0010011, immediate = 000000001010
        check_immediate(
            32'h00A00093,
            32'h0000000A
        );

        // ADDI: negative immediate (-5)
        // immediate = 111111111011
        check_immediate(
            32'hFFB00093,
            32'hFFFFFFFB
        );

        // LW: positive immediate (+16)
        check_immediate(
            32'h01002083,
            32'h00000010
        );

        // SW: positive immediate (+20)
        // S-type immediate = 000000010100
        check_immediate(
            32'h00202A23,
            32'h00000014
        );

        // SW: negative immediate (-8)
        // S-type immediate = 111111111000
        check_immediate(
            32'hFE202C23,
            32'hFFFFFFF8
        );

        // Unsupported opcode
        check_immediate(
            32'h00000033,
            32'h00000000
        );
        $display("IMMEDIATE GENERATOR TEST COMPLETE");
        $finish;
    end
endmodule