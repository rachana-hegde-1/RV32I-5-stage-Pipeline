// Testbench for alu : directed + 2000 random vectors, self-checking.
`timescale 1ns/1ps
module tb_alu;
    reg  [31:0] a, b;
    reg  [3:0]  ctl;
    wire [31:0] y;
    wire        z;
    integer errors, checks, i;
    reg  [31:0] exp;

    alu dut (.operand_a_in(a), .operand_b_in(b), .alu_control_in(ctl),
             .alu_result_out(y), .zero_out(z));

    // golden model (independent of the DUT's case statement)
    function [31:0] model;
        input [31:0] ma, mb; input [3:0] mc;
        begin
            if      (mc == 4'b0000) model = ma + mb;
            else if (mc == 4'b0001) model = ma - mb;
            else if (mc == 4'b0010) model = ma & mb;
            else if (mc == 4'b0011) model = ma | mb;
            else if (mc == 4'b0100) model = ma ^ mb;
            else                    model = 32'b0;
        end
    endfunction

    task check;
        input [31:0] ta, tb_; input [3:0] tc; input [255:0] name;
        begin
            a = ta; b = tb_; ctl = tc; #1;
            exp = model(ta, tb_, tc);
            checks = checks + 1;
            if (y !== exp || z !== (exp == 32'b0)) begin
                errors = errors + 1;
                $display("FAIL %0s: a=%h b=%h ctl=%b -> y=%h z=%b (expected y=%h z=%b)",
                         name, ta, tb_, tc, y, z, exp, (exp == 32'b0));
            end
        end
    endtask

    initial begin
        $dumpfile("sim/m3/tb_alu.vcd"); $dumpvars(0, tb_alu);
        errors = 0; checks = 0;

        // ---- the example in the mentor's spec: x1=5, x2=3 ----
        check(32'd5, 32'd3, 4'b0000, "ADD 5+3");        // 8
        check(32'd5, 32'd3, 4'b0001, "SUB 5-3");        // 2
        check(32'd5, 32'd3, 4'b0010, "AND 5&3");        // 1
        check(32'd5, 32'd3, 4'b0011, "OR  5|3");        // 7
        check(32'd5, 32'd3, 4'b0100, "XOR 5^3");        // 6
        if (y !== 32'd6) begin errors = errors + 1; $display("FAIL XOR value"); end

        // ---- corner cases ----
        check(32'hFFFFFFFF, 32'd1, 4'b0000, "ADD wrap");           // 0, zero=1
        check(32'd0,        32'd1, 4'b0001, "SUB underflow");      // FFFFFFFF
        check(32'h7FFFFFFF, 32'd1, 4'b0000, "ADD signed ovf");
        check(32'h80000000, 32'd1, 4'b0001, "SUB signed ovf");
        check(32'd7,        32'd7, 4'b0001, "SUB equal -> zero");  // zero=1
        check(32'hA5A5A5A5, 32'h5A5A5A5A, 4'b0010, "AND disjoint");// 0, zero=1
        check(32'hA5A5A5A5, 32'h5A5A5A5A, 4'b0011, "OR  all ones");
        check(32'hFFFFFFFF, 32'hFFFFFFFF, 4'b0100, "XOR same -> 0");
        check(32'd0,        32'd0,        4'b0000, "ADD 0+0");
        check(32'hFFFFFFFC, 32'd8,        4'b0000, "ADD neg imm (-4 + 8)");

        // ---- reserved codes must give 0 (and zero flag = 1) ----
        for (i = 5; i < 16; i = i + 1)
            check(32'hDEADBEEF, 32'h12345678, i[3:0], "reserved");

        // ---- 2000 random vectors over all 16 codes ----
        for (i = 0; i < 2000; i = i + 1)
            check($random, $random, $random, "random");

        $display("tb_alu: %0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("tb_alu: PASS"); else $display("tb_alu: FAIL");
        $finish;
    end
endmodule
