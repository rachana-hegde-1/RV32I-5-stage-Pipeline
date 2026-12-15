`timescale 1ns/1ps

module tb_forwarding_hazard_integration;

    reg clk = 0;
    reg rst = 1;

    integer errors = 0;
    integer stall_count = 0;
    integer fwd_a_exmem = 0;
    integer fwd_a_memwb = 0;
    integer fwd_b_exmem = 0;
    integer fwd_b_memwb = 0;

    reg priority_seen = 0;

    always #5 clk = ~clk;

    riscv_top dut (
        .clk(clk),
        .rst(rst)
    );

    defparam dut.u_imem.INIT_FILE = "program/program.hex";

    // I-type instruction encoder
    function [31:0] enc_i;
        input integer imm;
        input [4:0] rs1;
        input [2:0] funct3;
        input [4:0] rd;
        input [6:0] opcode;
        begin
            enc_i = {imm[11:0], rs1, funct3, rd, opcode};
        end
    endfunction

    // R-type instruction encoder
    function [31:0] enc_r;
        input [6:0] funct7;
        input [4:0] rs2;
        input [4:0] rs1;
        input [2:0] funct3;
        input [4:0] rd;
        input [6:0] opcode;
        begin
            enc_r = {funct7, rs2, rs1, funct3, rd, opcode};
        end
    endfunction

    // S-type instruction encoder
    function [31:0] enc_s;
        input integer imm;
        input [4:0] rs2;
        input [4:0] rs1;
        input [2:0] funct3;
        input [6:0] opcode;
        begin
            enc_s = {imm[11:5], rs2, rs1, funct3, imm[4:0], opcode};
        end
    endfunction

    task check;
        input condition;
        input [8*64-1:0] test_name;
        begin
            if (condition === 1'b1) begin
                $display("PASS: %0s", test_name);
            end else begin
                $display("FAIL: %0s", test_name);
                errors = errors + 1;
            end
        end
    endtask

    // Monitor forwarding and stalls at the falling edge.
    always @(negedge clk) begin
        if (!rst) begin

            if (dut.stall_out === 1'b1)
                stall_count = stall_count + 1;

            if (dut.forward_a == 2'b10)
                fwd_a_exmem = fwd_a_exmem + 1;

            if (dut.forward_a == 2'b01)
                fwd_a_memwb = fwd_a_memwb + 1;

            if (dut.forward_b == 2'b10)
                fwd_b_exmem = fwd_b_exmem + 1;

            if (dut.forward_b == 2'b01)
                fwd_b_memwb = fwd_b_memwb + 1;

            // Both older instructions write the same source register.
            // EX/MEM must take priority over MEM/WB.
            if ((dut.exmem_reg_write_en_out === 1'b1) &&
                (dut.memwb_reg_write_en_out === 1'b1) &&
                (dut.exmem_rd_out != 0) &&
                (dut.exmem_rd_out == dut.idex_rs1_addr_out) &&
                (dut.memwb_rd_out == dut.idex_rs1_addr_out) &&
                (dut.forward_a == 2'b10))
                priority_seen = 1'b1;
        end
    end

    integer i;

    initial begin
        $display("==============================================");
        $display(" FORWARDING + HAZARD INTEGRATION REGRESSION");
        $display("==============================================");

        // Allow reset to initialize the processor.
        repeat (2) @(posedge clk);
        #1;

        // Fill instruction memory with NOPs.
        for (i = 0; i < 64; i = i + 1)
            dut.u_imem.mem[i] = 32'h00000013;

        // Initialize the data locations used by the test.
        dut.u_dmem.mem[0] = 0;
        dut.u_dmem.mem[1] = 0;
        dut.u_dmem.mem[2] = 0;
        dut.u_dmem.mem[3] = 12;

        // ------------------------------------------------
        // Basic setup
        // ------------------------------------------------
        dut.u_imem.mem[0] = enc_i(10, 0, 3'b000, 1, 7'b0010011);
        // addi x1, x0, 10

        dut.u_imem.mem[1] = enc_i(20, 0, 3'b000, 2, 7'b0010011);
        // addi x2, x0, 20

        // Both operands require forwarding:
        // x1 from MEM/WB, x2 from EX/MEM.
        dut.u_imem.mem[2] = enc_r(0, 2, 1, 3'b000, 3, 7'b0110011);
        // add x3, x1, x2

        // EX/MEM forwarding to operand A.
        dut.u_imem.mem[3] = enc_i(1, 3, 3'b000, 4, 7'b0010011);
        // addi x4, x3, 1

        dut.u_imem.mem[4] = enc_i(0, 0, 3'b000, 5, 7'b0010011);
        // addi x5, x0, 0

        // MEM/WB forwarding to store data.
        dut.u_imem.mem[5] = enc_s(0, 4, 5, 3'b010, 7'b0100011);
        // sw x4, 0(x5)

        // ------------------------------------------------
        // Load-use hazard: LW followed by dependent ADD.
        // Exactly one stall is expected.
        // ------------------------------------------------
        dut.u_imem.mem[6] = enc_i(0, 5, 3'b010, 6, 7'b0000011);
        // lw x6, 0(x5)

        dut.u_imem.mem[7] = enc_r(0, 1, 6, 3'b000, 7, 7'b0110011);
        // add x7, x6, x1

        // EX/MEM forwarding to store data.
        dut.u_imem.mem[8] = enc_s(4, 7, 5, 3'b010, 7'b0100011);
        // sw x7, 4(x5)

        // ------------------------------------------------
        // Load-use hazard: LW followed by dependent SW.
        // Exactly one stall is expected.
        // ------------------------------------------------
        dut.u_imem.mem[9] = enc_i(4, 5, 3'b010, 8, 7'b0000011);
        // lw x8, 4(x5)

        dut.u_imem.mem[10] = enc_s(8, 8, 5, 3'b010, 7'b0100011);
        // sw x8, 8(x5)

        // ------------------------------------------------
        // False-stall test:
        // Immediate bits [24:20] equal the preceding load's rd,
        // but ADDI does not use rs2.
        // No stall is expected.
        // ------------------------------------------------
        dut.u_imem.mem[11] = enc_i(0, 5, 3'b010, 14, 7'b0000011);
        // lw x14, 0(x5)

        dut.u_imem.mem[12] = enc_i(14, 0, 3'b000, 15, 7'b0010011);
        // addi x15, x0, 14

        // A load to x0 must not create a load-use stall.
        dut.u_imem.mem[13] = enc_i(0, 5, 3'b010, 0, 7'b0000011);
        // lw x0, 0(x5)

        dut.u_imem.mem[14] = enc_i(1, 0, 3'b000, 16, 7'b0010011);
        // addi x16, x0, 1

        // ------------------------------------------------
        // EX/MEM priority test.
        // Two consecutive writes to x19, then a consumer.
        // The newest value (2) must be selected.
        // ------------------------------------------------
        dut.u_imem.mem[15] = enc_i(3, 0, 3'b000, 17, 7'b0010011);
        // addi x17, x0, 3

        dut.u_imem.mem[16] = enc_r(0, 1, 17, 3'b000, 18, 7'b0110011);
        // add x18, x17, x1

        dut.u_imem.mem[17] = enc_i(1, 0, 3'b000, 19, 7'b0010011);
        // addi x19, x0, 1

        dut.u_imem.mem[18] = enc_i(2, 0, 3'b000, 19, 7'b0010011);
        // addi x19, x0, 2

        dut.u_imem.mem[19] = enc_r(0, 0, 19, 3'b000, 20, 7'b0110011);
        // add x20, x19, x0

        // LW -> SW dependency through store base address (RS1)
        dut.u_imem.mem[20] = enc_i(12, 0, 3'b010, 21, 7'b0000011);
        // lw x21, 12(x0)

        dut.u_imem.mem[21] = enc_s(0, 1, 21, 3'b010, 7'b0100011);
        // sw x1, 0(x21)

        // Back-to-back load-use dependency pair 1
        dut.u_imem.mem[22] = enc_i(0, 0, 3'b010, 22, 7'b0000011);
        // lw x22, 0(x0)

        dut.u_imem.mem[23] = enc_r(0, 1, 22, 3'b000, 23, 7'b0110011);
        // add x23, x22, x1

        // Back-to-back load-use dependency pair 2
        dut.u_imem.mem[24] = enc_i(0, 0, 3'b010, 24, 7'b0000011);
        // lw x24, 0(x0)

        dut.u_imem.mem[25] = enc_r(0, 2, 24, 3'b000, 25, 7'b0110011);
        // add x25, x24, x2

        // Both operands depend on the same preceding load
        dut.u_imem.mem[26] = enc_i(0, 0, 3'b010, 26, 7'b0000011);
        // lw x26, 0(x0)

        dut.u_imem.mem[27] = enc_r(0, 26, 26, 3'b000, 27, 7'b0110011);
        // add x27, x26, x26

        // Stall recovery followed by another forwarding dependency
        dut.u_imem.mem[28] = enc_i(0, 0, 3'b010, 28, 7'b0000011);
        // lw x28, 0(x0)

        dut.u_imem.mem[29] = enc_r(0, 1, 28, 3'b000, 29, 7'b0110011);
        // add x29, x28, x1

        dut.u_imem.mem[30] = enc_i(5, 29, 3'b000, 30, 7'b0010011);
        // addi x30, x29, 5

        // Release reset after instructions have been loaded.
        @(negedge clk);
        #1 rst = 0;

        // Allow the program and pipeline to drain.
        repeat (55) @(posedge clk);
        #2;

        $display("");
        $display("============== FUNCTIONAL CHECKS ==============");

        check(dut.u_regfile.regs[3] == 30,
              "EX/MEM and MEM/WB forwarding: x3 = 30");

        check(dut.u_regfile.regs[4] == 31,
              "Immediate dependent instruction: x4 = 31");

        check(dut.u_dmem.mem[0] == 31,
              "MEM/WB forwarding to store data");

        check(dut.u_regfile.regs[6] == 31,
              "Load result reaches x6");

        check(dut.u_regfile.regs[7] == 41,
              "Load-use dependency resolved: x7 = 41");

        check(dut.u_dmem.mem[1] == 41,
              "EX/MEM forwarding to store data");

        check(dut.u_regfile.regs[8] == 41,
              "Second load returns correct value");

        check(dut.u_dmem.mem[2] == 41,
              "Load-to-store dependency resolved");

        check(dut.u_regfile.regs[15] == 14,
              "ADDI immediate field does not cause false stall");

        check(dut.u_regfile.regs[16] == 1,
              "Load to x0 does not create false stall");

        check(dut.u_regfile.regs[18] == 13,
              "EX/MEM forwarding after register setup");

        check(dut.u_regfile.regs[20] == 2,
              "EX/MEM wins over older MEM/WB value");

        check(dut.u_regfile.regs[21] == 12,
              "Loaded base address reaches x21");

        check(dut.u_dmem.mem[3] == 10,
              "LW-to-SW base-address dependency resolved");

        check(dut.u_regfile.regs[22] == 31,
              "First back-to-back load result");

        check(dut.u_regfile.regs[23] == 41,
              "First back-to-back load-use dependency");

        check(dut.u_regfile.regs[24] == 31,
              "Second back-to-back load result");

        check(dut.u_regfile.regs[25] == 51,
              "Second back-to-back load-use dependency");

        check(dut.u_regfile.regs[26] == 31,
              "Load result reaches both-operand dependency");

        check(dut.u_regfile.regs[27] == 62,
              "Both operands forwarded from same load");

        check(dut.u_regfile.regs[28] == 31,
              "Load result after previous dependencies");

        check(dut.u_regfile.regs[29] == 41,
              "Load-use dependency after previous stalls");

        check(dut.u_regfile.regs[30] == 46,
              "Forwarding resumes correctly after stall");

        $display("");
        $display("===== DEBUG: STALL RECOVERY =====");
        $display("x1  = %0d", dut.u_regfile.regs[1]);
        $display("x28 = %0d", dut.u_regfile.regs[28]);
        $display("x29 = %0d", dut.u_regfile.regs[29]);
        $display("x30 = %0d", dut.u_regfile.regs[30]);
        $display("dmem[0] = %0d", dut.u_dmem.mem[0]);

        check(dut.u_regfile.regs[0] == 0,
              "x0 remains zero");

        $display("");
        $display("============== PIPELINE CHECKS =================");

        check(stall_count == 7,
              "Exactly seven load-use stall cycles");

        check(fwd_a_exmem > 0,
              "Observed EX/MEM forwarding on operand A");

        check(fwd_a_memwb > 0,
              "Observed MEM/WB forwarding on operand A");

        check(fwd_b_exmem > 0,
              "Observed EX/MEM forwarding on operand B");

        check(fwd_b_memwb > 0,
              "Observed MEM/WB forwarding on operand B");

        check(priority_seen == 1,
              "EX/MEM forwarding priority explicitly observed");

        $display("");
        $display("Stall cycles       : %0d", stall_count);
        $display("A: EX/MEM forwards : %0d", fwd_a_exmem);
        $display("A: MEM/WB forwards : %0d", fwd_a_memwb);
        $display("B: EX/MEM forwards : %0d", fwd_b_exmem);
        $display("B: MEM/WB forwards : %0d", fwd_b_memwb);

        $display("");
        if (errors == 0)
            $display("PASS: FORWARDING + HAZARD INTEGRATION");
        else
            $display("FAIL: %0d integration check(s) failed", errors);

        $finish;
    end

    initial begin
        #10000;
        $display("FAIL: Integration testbench timeout");
        $finish;
    end

endmodule
