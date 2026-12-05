`timescale 1ns/1ps
// ============================================================================
// tb_riscv_top_extra.v  --  OPTIONAL extended test (program/program_extra.hex)
//
// The spec's reference program (tb_riscv_top.v) only uses small positive
// immediates and memory offset 0. This test also covers:
//   - negative and extreme ADDI immediates (-7, +2047, -2048)
//   - SW / LW with a non-zero and a NEGATIVE offset (S-type immediate split)
//   - a store followed immediately by a load of the same address
//   - unsupported instructions (sll, andi, lui, beq, sra) must do nothing
//   - writes to x0 are ignored and x0 reads as 0
//
//  idx  instruction                       effect
//   0   addi x1, x0, 100                  x1  = 100
//   1   addi x2, x0, -7                   x2  = 0xFFFFFFF9
//   2   addi x3, x0, 2047                 x3  = 0x000007FF
//   3   addi x4, x0, -2048                x4  = 0xFFFFF800
//  4-6  nop
//   7   sw   x2, 8(x1)                    dmem[27] = 0xFFFFFFF9
//   8   lw   x5, 8(x1)                    x5  = 0xFFFFFFF9  (right after the store)
//   9   sw   x3, -4(x1)                   dmem[24] = 0x000007FF
//  10   sw   x4, 0(x1)                    dmem[25] = 0xFFFFF800
//  11   lw   x6, -4(x1)                   x6  = 0x000007FF
//  12   lw   x7, 0(x1)                    x7  = 0xFFFFF800
//  13   add  x8,  x2, x3                  x8  = 2040
//  14   sub  x9,  x2, x3                  x9  = -2054 = 0xFFFFF7FA
//  15   xor  x10, x3, x4                  x10 = 0xFFFFFFFF
//  16   and  x11, x3, x4                  x11 = 0
//  17   or   x12, x3, x4                  x12 = 0xFFFFFFFF
//  18-22 sll / andi / lui / beq / sra     unsupported: x13..x16 stay 0
//  23   addi x0, x0, 5                    ignored
// 24-26 nop
//  27   add  x17, x0, x1                  x17 = 100 (x0 reads 0)
// ============================================================================

`ifndef REGS
  `define REGS registers
`endif

module tb_riscv_top_extra;

    reg clk = 1'b0;
    reg rst = 1'b1;

    integer errors   = 0;
    integer cycle    = 0;
    integer wb_count = 0;
    reg [31:0] snoop_imm = 32'hxxxxxxxx;   // immediate seen in Decode for 'sw x3, -4(x1)'

    always #5 clk = ~clk;

    riscv_top dut (.clk(clk), .rst(rst));
    defparam dut.u_imem.INIT_FILE = "program/program_extra.hex";

    task check;
        input [31:0]      got;
        input [31:0]      expected;
        input [8*32-1:0]  name;
        begin
            if (got !== expected) begin
                $display("  FAIL  %0s : got 0x%08h, expected 0x%08h", name, got, expected);
                errors = errors + 1;
            end else
                $display("  ok    %0s : 0x%08h", name, got);
        end
    endtask

    always @(negedge clk) begin
        if (!rst) begin
            cycle = cycle + 1;

            // Invariant: x0 must hold 0 at all times (checked every cycle, because a
            // later NOP would overwrite a wrongly written value and hide the bug).
            if (dut.u_regfile.`REGS[0] !== 32'd0) begin
                $display("  FAIL  x0 holds 0x%08h in cycle %0d (must always be 0)", dut.u_regfile.`REGS[0], cycle);
                errors = errors + 1;
            end
            // Snoop the Decode-stage immediate of 'sw x3, -4(x1)' (S-type, negative).
            // Memory ignores address bits above 7, so a missing sign-extension would
            // be invisible in the final memory contents; look at the generator output.
            if (dut.ifid_instruction_out === 32'hFE30AE23)
                snoop_imm = dut.immediate_out;

            $write("cyc %2d | PC=%08h | IF/ID=%08h | ", cycle, dut.pc_out, dut.ifid_instruction_out);
            if (dut.memwb_reg_write_en_out && dut.memwb_rd_out != 5'd0) begin
                $display("WB: x%0d <= 0x%08h", dut.memwb_rd_out, dut.writeback_data_out);
                wb_count = wb_count + 1;
            end else
                $display("WB: -");
        end
    end

    initial begin
        $dumpfile("sim/tb_riscv_top_extra.vcd");
        $dumpvars(0, tb_riscv_top_extra);

        $display("==== RV32I 5-stage pipeline: tb_riscv_top_extra ====");

        repeat (2) @(posedge clk);
        @(negedge clk) rst = 1'b0;
        $display("[reset released]");

        repeat (40) @(posedge clk);
        #1;

        $display("");
        $display("---- Final checks ----");
        check(dut.u_imem.mem[0],           32'h06400093, "program loaded (mem[0])");
        check(dut.u_regfile.`REGS[1],      32'd100,      "x1  addi 100");
        check(dut.u_regfile.`REGS[2],      32'hFFFFFFF9, "x2  addi -7");
        check(dut.u_regfile.`REGS[3],      32'h000007FF, "x3  addi 2047");
        check(dut.u_regfile.`REGS[4],      32'hFFFFF800, "x4  addi -2048");
        check(dut.u_regfile.`REGS[5],      32'hFFFFFFF9, "x5  lw 8(x1), right after sw");
        check(dut.u_regfile.`REGS[6],      32'h000007FF, "x6  lw -4(x1)");
        check(dut.u_regfile.`REGS[7],      32'hFFFFF800, "x7  lw 0(x1)");
        check(dut.u_regfile.`REGS[8],      32'd2040,     "x8  add -7 + 2047");
        check(dut.u_regfile.`REGS[9],      32'hFFFFF7FA, "x9  sub -7 - 2047");
        check(dut.u_regfile.`REGS[10],     32'hFFFFFFFF, "x10 xor");
        check(dut.u_regfile.`REGS[11],     32'h00000000, "x11 and");
        check(dut.u_regfile.`REGS[12],     32'hFFFFFFFF, "x12 or");
        check(dut.u_regfile.`REGS[13],     32'h00000000, "x13 sll ignored");
        check(dut.u_regfile.`REGS[14],     32'h00000000, "x14 andi ignored");
        check(dut.u_regfile.`REGS[15],     32'h00000000, "x15 lui ignored");
        check(dut.u_regfile.`REGS[16],     32'h00000000, "x16 sra ignored");
        check(dut.u_regfile.`REGS[17],     32'd100,      "x17 add x0 + x1 (x0 reads 0)");
        check(dut.u_regfile.`REGS[0],      32'h00000000, "x0  write ignored");
        check(snoop_imm,                   32'hFFFFFFFC, "S-type imm of sw -4(x1)");
        check(dut.u_dmem.mem[27],          32'hFFFFFFF9, "dmem[27] sw 8(x1)");
        check(dut.u_dmem.mem[24],          32'h000007FF, "dmem[24] sw -4(x1)");
        check(dut.u_dmem.mem[25],          32'hFFFFF800, "dmem[25] sw 0(x1)");
        check(dut.pc_out,                  32'd160,      "PC = 4 per cycle (beq ignored)");
        check(wb_count,                    13,           "register write-back count");

        $display("");
        if (errors == 0) $display("PASS  tb_riscv_top_extra  (all checks passed)");
        else             $display("FAIL  tb_riscv_top_extra  (%0d check(s) failed)", errors);
        $finish;
    end

    initial begin
        #8000;
        $display("FAIL  tb_riscv_top_extra  (timeout)");
        $finish;
    end

endmodule
