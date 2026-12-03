`timescale 1ns/1ps
// ============================================================================
// tb_riscv_top.v  --  full-processor testbench (spec v1.1, Sections 10 and 11)
//
//  * 10 ns clock, rst = 1 for the first 2 cycles, then 25 cycles of program.hex
//  * prints a cycle-by-cycle trace (PC, instruction in Decode, write-backs)
//  * checks the registers and data memory against the Section 10.1 table
//  * dumps a waveform to sim/tb_riscv_top.vcd
//  * prints PASS or FAIL at the end
//
// Run from the PROJECT ROOT (see README.txt) so the relative paths below work.
// ============================================================================

// Spec Section 11 names the register array "regs"; the team's register_file
// currently calls it "registers". Change here, or compile with -DREGS=regs.
`ifndef REGS
  `define REGS registers
`endif

module tb_riscv_top;

    reg clk = 1'b0;
    reg rst = 1'b1;

    integer errors   = 0;
    integer cycle    = 0;      // counts clock edges after reset is released
    integer wb_count = 0;      // register write-backs to x1..x31

    // 10 ns period (spec Section 11)
    always #5 clk = ~clk;

    // ---- Device under test ------------------------------------------------
    riscv_top dut (.clk(clk), .rst(rst));

    // Load the reference program from the project folder, so the simulation
    // does not depend on where program.hex was copied.
    defparam dut.u_imem.INIT_FILE = "program/program.hex";

    // ---- Self-checking helper ---------------------------------------------
    task check;
        input [31:0]      got;
        input [31:0]      expected;
        input [8*28-1:0]  name;
        begin
            if (got !== expected) begin
                $display("  FAIL  %0s : got %0d (0x%08h), expected %0d", name, got, got, expected);
                errors = errors + 1;
            end else
                $display("  ok    %0s : %0d", name, got);
        end
    endtask

    // ---- Cycle-by-cycle trace (sampled on the falling edge, signals stable) --
    always @(negedge clk) begin
        if (!rst) begin
            cycle = cycle + 1;
            // Invariant: x0 must hold 0 at all times
            if (dut.u_regfile.`REGS[0] !== 32'd0) begin
                $display("  FAIL  x0 holds 0x%08h in cycle %0d (must always be 0)", dut.u_regfile.`REGS[0], cycle);
                errors = errors + 1;
            end
            $write("cyc %2d | PC=%08h | IF/ID=%08h | ", cycle, dut.pc_out, dut.ifid_instruction_out);
            if (dut.memwb_reg_write_en_out && dut.memwb_rd_out != 5'd0) begin
                $display("WB: x%0d <= %0d", dut.memwb_rd_out, dut.writeback_data_out);
                wb_count = wb_count + 1;
            end else
                $display("WB: -");
        end
    end

    // ---- Main sequence ------------------------------------------------------
    initial begin
        $dumpfile("sim/tb_riscv_top.vcd");
        $dumpvars(0, tb_riscv_top);

        $display("==== RV32I 5-stage pipeline: tb_riscv_top ====");

        // Reset for 2 clock cycles
        repeat (2) @(posedge clk);
        #1;
        $display("[reset] PC=%08h  x1=%0d  x3=%0d  (expect 0, 0, 0)",
                 dut.pc_out, dut.u_regfile.`REGS[1], dut.u_regfile.`REGS[3]);
        check(dut.pc_out,                  0, "PC during reset");
        check(dut.u_regfile.`REGS[1],      0, "x1 during reset");
        @(negedge clk) rst = 1'b0;
        $display("[reset released]");

        // Run 25 cycles (spec Section 10.1: last write-back is in cycle 19)
        repeat (25) @(posedge clk);
        #1;

        $display("");
        $display("---- Final checks (spec Section 10.1) ----");
        check(dut.u_imem.mem[0],           32'h00500093, "program loaded (mem[0])");
        check(dut.u_regfile.`REGS[1],      5,            "x1");
        check(dut.u_regfile.`REGS[2],      3,            "x2");
        check(dut.u_regfile.`REGS[3],      8,            "x3 = x1 + x2");
        check(dut.u_regfile.`REGS[4],      2,            "x4 = x1 - x2");
        check(dut.u_regfile.`REGS[5],      1,            "x5 = x1 & x2");
        check(dut.u_regfile.`REGS[6],      7,            "x6 = x1 | x2");
        check(dut.u_regfile.`REGS[7],      6,            "x7 = x1 ^ x2");
        check(dut.u_dmem.mem[0],           8,            "dmem[0] (from SW)");
        check(dut.u_regfile.`REGS[8],      8,            "x8 (from LW)");
        check(dut.u_regfile.`REGS[0],      0,            "x0 always 0");
        check(wb_count,                    8,            "register write-back count");

        $display("");
        if (errors == 0) $display("PASS  tb_riscv_top  (all checks passed)");
        else             $display("FAIL  tb_riscv_top  (%0d check(s) failed)", errors);
        $finish;
    end

    // ---- Safety net: stop a hung simulation ------------------------------------
    initial begin
        #5000;
        $display("FAIL  tb_riscv_top  (timeout)");
        $finish;
    end

endmodule
