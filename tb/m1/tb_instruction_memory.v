`timescale 1ns/1ps

module tb_instruction_memory;

    reg  [31:0] pc_in;
    wire [31:0] instruction_out;
    integer     errors;

    instruction_memory #(.INIT_FILE("program/program.hex")) dut (.pc_in(pc_in), .instruction_out(instruction_out));

    task check(input [31:0] addr, input [31:0] expected);
        begin
            pc_in = addr;
            #1;
            if (instruction_out !== expected) begin
                $display("FAIL addr %0d: got %h, expected %h", addr, instruction_out, expected);
                errors = errors + 1;
            end else
                $display("ok   addr %0d -> %h", addr, instruction_out);
        end
    endtask

    initial begin
        $dumpfile("sim/m1/tb_instruction_memory.vcd");
        $dumpvars(0, tb_instruction_memory);
        errors = 0;
        check(32'd0,   32'h00500093);
        check(32'd4,   32'h00300113);
        check(32'd8,   32'h00000013);
        check(32'd20,  32'h002081B3);
        check(32'd24,  32'h40208233);
        check(32'd40,  32'h00302023);
        check(32'd44,  32'h00002403);
        check(32'd56,  32'h00000013);
        check(32'd60,  32'h00000013);
        check(32'd252, 32'h00000013);
        check(32'd256, 32'h00500093);
        check(32'd1,   32'h00500093);
        if (errors == 0) $display("PASS: tb_instruction_memory");
        else             $display("FAIL: tb_instruction_memory (%0d errors)", errors);
        $finish;
    end

endmodule
