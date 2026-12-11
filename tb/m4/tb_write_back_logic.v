`timescale 1ns/1ps
// ============================================================================
// tb_write_back_logic.v  --  testbench for write_back_logic (M4, Write-Back)
//
// write_back_logic is a purely combinational 2:1 mux (spec Section 5.2):
//     mem_to_reg_sel_in = 0 -> writeback_data_out = alu_result_in   (R-type, ADDI)
//     mem_to_reg_sel_in = 1 -> writeback_data_out = mem_data_in     (LW)
//
// Tests:  spec examples | fixed patterns | walking ones/zeros on every bit of
//         both inputs | unselected input must not matter (even if it is X) |
//         select toggling with no clock | 500 random vectors
//
// Run from the project root:
//   mkdir -p sim
//   iverilog -g2001 -o sim/tb_write_back_logic.vvp tb/M4/tb_write_back_logic.v rtl/M4/write_back_logic.v
//   vvp sim/tb_write_back_logic.vvp | tee sim/tb_write_back_logic.log
//   gtkwave sim/tb_write_back_logic.vcd &
// ============================================================================
module tb_write_back_logic;

    reg  [31:0] alu_result_in = 32'd0;
    reg  [31:0] mem_data_in   = 32'd0;
    reg         mem_to_reg_sel_in = 1'b0;
    wire [31:0] writeback_data_out;

    integer errors = 0;
    integer checks = 0;
    integer e0;
    integer i;
    integer seed = 20261211;
    reg [31:0] ra, rm;
    reg        rs;

    write_back_logic dut (
        .alu_result_in     (alu_result_in),
        .mem_data_in       (mem_data_in),
        .mem_to_reg_sel_in (mem_to_reg_sel_in),
        .writeback_data_out(writeback_data_out));

    // Compare the output with an expected value (verbose = 1 prints passing lines too)
    task expect_val;
        input [31:0]     want;
        input            verbose;
        input [8*48-1:0] name;
        begin
            checks = checks + 1;
            if (writeback_data_out !== want) begin
                errors = errors + 1;
                $display("  FAIL  %0s : alu=%h mem=%h sel=%b -> got %h, expected %h",
                         name, alu_result_in, mem_data_in, mem_to_reg_sel_in, writeback_data_out, want);
            end else if (verbose)
                $display("  ok    %0s : sel=%b -> %h", name, mem_to_reg_sel_in, writeback_data_out);
        end
    endtask

    // Apply inputs, let the combinational logic settle, compare with the reference mux
    task apply;
        input [31:0]     a;
        input [31:0]     m;
        input            s;
        input            verbose;
        input [8*48-1:0] name;
        begin
            alu_result_in = a;
            mem_data_in = m;
            mem_to_reg_sel_in = s;
            #1;
            expect_val(s ? m : a, verbose, name);
        end
    endtask

    initial begin
        $dumpfile("sim/m4/tb_write_back_logic.vcd");
        $dumpvars(0, tb_write_back_logic);
        $display("==== tb_write_back_logic ====");

        $display("-- spec behaviour (alu_result = 8, mem_data = 0xFFFF1234) --");
        apply(32'h00000008, 32'hFFFF1234, 1'b0, 1, "R-type/ADDI (sel=0) selects alu_result");
        apply(32'h00000008, 32'hFFFF1234, 1'b1, 1, "LW (sel=1) selects mem_data");

        $display("-- fixed patterns --");
        apply(32'h00000000, 32'h00000000, 1'b0, 1, "zeros, sel=0");
        apply(32'h00000000, 32'h00000000, 1'b1, 1, "zeros, sel=1");
        apply(32'hFFFFFFFF, 32'h00000000, 1'b0, 1, "alu all ones, mem zero, sel=0");
        apply(32'hFFFFFFFF, 32'h00000000, 1'b1, 1, "alu all ones, mem zero, sel=1");
        apply(32'h00000000, 32'hFFFFFFFF, 1'b0, 1, "alu zero, mem all ones, sel=0");
        apply(32'h00000000, 32'hFFFFFFFF, 1'b1, 1, "alu zero, mem all ones, sel=1");
        apply(32'hAAAAAAAA, 32'h55555555, 1'b0, 1, "alternating bits, sel=0");
        apply(32'hAAAAAAAA, 32'h55555555, 1'b1, 1, "alternating bits, sel=1");
        apply(32'h80000000, 32'h7FFFFFFF, 1'b0, 1, "sign-bit boundary, sel=0");
        apply(32'h80000000, 32'h7FFFFFFF, 1'b1, 1, "sign-bit boundary, sel=1");
        apply(32'hCAFEF00D, 32'hCAFEF00D, 1'b0, 1, "both inputs equal, sel=0");
        apply(32'hCAFEF00D, 32'hCAFEF00D, 1'b1, 1, "both inputs equal, sel=1");

        $display("-- walking one / walking zero on every bit of both inputs --");
        e0 = errors;
        for (i = 0; i < 32; i = i + 1) begin
            apply(32'b1 << i,    ~(32'b1 << i), 1'b0, 0, "walking one on alu, sel=0");
            apply(32'b1 << i,    ~(32'b1 << i), 1'b1, 0, "walking one on alu, sel=1");
            apply(~(32'b1 << i),  32'b1 << i,   1'b0, 0, "walking one on mem, sel=0");
            apply(~(32'b1 << i),  32'b1 << i,   1'b1, 0, "walking one on mem, sel=1");
        end
        if (errors == e0) $display("  ok    128 vectors: all 32 bits of both paths pass");

        $display("-- the unselected input must not affect the output --");
        apply(32'h000000AB, 32'hxxxxxxxx, 1'b0, 1, "sel=0, mem_data is X (unwritten memory)");
        apply(32'hxxxxxxxx, 32'h000000CD, 1'b1, 1, "sel=1, alu_result is X");
        e0 = errors;
        alu_result_in = 32'hA5A5A5A5;
        mem_to_reg_sel_in = 1'b0;
        for (i = 0; i < 8; i = i + 1) begin
            mem_data_in = $random(seed);
            #1;
            expect_val(32'hA5A5A5A5, 0, "mem_data changes while sel=0");
        end
        mem_data_in = 32'h5A5A5A5A;
        mem_to_reg_sel_in = 1'b1;
        for (i = 0; i < 8; i = i + 1) begin
            alu_result_in = $random(seed);
            #1;
            expect_val(32'h5A5A5A5A, 0, "alu_result changes while sel=1");
        end
        if (errors == e0) $display("  ok    16 changes of the unselected input: output unchanged");

        $display("-- select toggles with no clock (purely combinational) --");
        e0 = errors;
        alu_result_in = 32'h11111111;
        mem_data_in   = 32'h22222222;
        for (i = 0; i < 8; i = i + 1) begin
            mem_to_reg_sel_in = i[0];
            #1;
            expect_val(i[0] ? 32'h22222222 : 32'h11111111, 0, "select toggle");
        end
        if (errors == e0) $display("  ok    output follows the select within 1 ns");

        $display("-- 500 random vectors --");
        e0 = errors;
        for (i = 0; i < 500; i = i + 1) begin
            ra = $random(seed);
            rm = $random(seed);
            rs = $random(seed);
            apply(ra, rm, rs, 0, "random vector");
        end
        if (errors == e0) $display("  ok    500 random vectors match the reference mux");

        $display("");
        if (errors == 0) $display("PASS  tb_write_back_logic  (%0d checks, 0 errors)", checks);
        else             $display("FAIL  tb_write_back_logic  (%0d of %0d checks failed)", errors, checks);
        $finish;
    end

    // Safety net: stop a hung simulation
    initial begin
        #100000;
        $display("FAIL  tb_write_back_logic  (timeout)");
        $finish;
    end

endmodule
