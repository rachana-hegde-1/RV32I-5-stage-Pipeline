`timescale 1ns/1ps
// ============================================================================
// tb_data_memory.v  --  testbench for data_memory (M4, Memory stage)
//
// Spec (Sections 6.4 and 9):
//   64 words (ADDR_BITS = 6), array named "mem", word index = addr_in[7:2]
//   (addr_in[1:0] and addr_in[31:8] are ignored)
//   write: on the RISING clk edge when mem_write_en_in = 1
//   read : combinational, returns 0 when mem_read_en_in = 0
//   no reset: contents are unknown (X) until written; a testbench may preload
//             words by hierarchical access (dut.mem[n] = ...)
//
// Tests:  read disabled returns 0 | basic store/load incl. last word |
//         all 64 words (no aliasing) | byte offset ignored | upper address
//         bits ignored | write enable low | write is synchronous (old data
//         before the edge, new data after) | read-enable gating | overwrite |
//         hierarchical preload | a second instance with ADDR_BITS = 2
//
// Run from the project root:
//   mkdir -p sim
//   iverilog -g2001 -o sim/tb_data_memory.vvp tb/M4/tb_data_memory.v rtl/M4/data_memory.v
//   vvp sim/tb_data_memory.vvp | tee sim/tb_data_memory.log
//   gtkwave sim/tb_data_memory.vcd &
// ============================================================================
module tb_data_memory;

    reg         clk = 1'b0;
    reg  [31:0] addr_in         = 32'd0;
    reg  [31:0] write_data_in   = 32'd0;
    reg         mem_read_en_in  = 1'b0;
    reg         mem_write_en_in = 1'b0;
    wire [31:0] read_data_out;     // default 64-word memory
    wire [31:0] read_data_small;   // 4-word memory (ADDR_BITS = 2), same stimulus

    integer errors = 0;
    integer checks = 0;
    integer e0;
    integer i;
    reg [31:0] v5, v7, old9;

    // Rising edges at 5, 15, 25 ns ...   falling edges at 10, 20, 30 ns ...
    always #5 clk = ~clk;

    data_memory dut (
        .clk(clk), .addr_in(addr_in), .write_data_in(write_data_in),
        .mem_read_en_in(mem_read_en_in), .mem_write_en_in(mem_write_en_in),
        .read_data_out(read_data_out));

    data_memory #(.ADDR_BITS(2)) dut_small (
        .clk(clk), .addr_in(addr_in), .write_data_in(write_data_in),
        .mem_read_en_in(mem_read_en_in), .mem_write_en_in(mem_write_en_in),
        .read_data_out(read_data_small));

    // ---- helpers -----------------------------------------------------------
    task expect_rd;                      // compare read_data_out with a value
        input [31:0]     want;
        input            verbose;
        input [8*48-1:0] name;
        begin
            checks = checks + 1;
            if (read_data_out !== want) begin
                errors = errors + 1;
                $display("  FAIL  %0s : addr=0x%08h got 0x%08h, expected 0x%08h",
                         name, addr_in, read_data_out, want);
            end else if (verbose)
                $display("  ok    %0s : [0x%08h] = 0x%08h", name, addr_in, read_data_out);
        end
    endtask

    task expect_small;                   // compare the 4-word memory's output
        input [31:0]     want;
        input [8*48-1:0] name;
        begin
            checks = checks + 1;
            if (read_data_small !== want) begin
                errors = errors + 1;
                $display("  FAIL  %0s : addr=0x%08h got 0x%08h, expected 0x%08h",
                         name, addr_in, read_data_small, want);
            end else
                $display("  ok    %0s : [0x%08h] = 0x%08h", name, addr_in, read_data_small);
        end
    endtask

    task expect_mem;                     // look straight into the array dut.mem[index]
        input integer    index;
        input [31:0]     want;
        input [8*48-1:0] name;
        begin
            checks = checks + 1;
            if (dut.mem[index] !== want) begin
                errors = errors + 1;
                $display("  FAIL  %0s : mem[%0d] = 0x%08h, expected 0x%08h", name, index, dut.mem[index], want);
            end else
                $display("  ok    %0s : mem[%0d] = 0x%08h", name, index, dut.mem[index]);
        end
    endtask

    task store;                          // set up at a falling edge, written at the next rising edge
        input [31:0] a;
        input [31:0] d;
        begin
            @(negedge clk);
            addr_in = a; write_data_in = d; mem_write_en_in = 1'b1; mem_read_en_in = 1'b0;
            @(negedge clk);
            mem_write_en_in = 1'b0;
        end
    endtask

    task load;                           // combinational read: enable, settle, compare
        input [31:0]     a;
        input [31:0]     want;
        input            verbose;
        input [8*48-1:0] name;
        begin
            addr_in = a; mem_read_en_in = 1'b1; mem_write_en_in = 1'b0;
            #1;
            expect_rd(want, verbose, name);
        end
    endtask

    // ---- test sequence -------------------------------------------------------
    initial begin
        $dumpfile("sim/m4/tb_data_memory.vcd");
        $dumpvars(0, tb_data_memory);
        $display("==== tb_data_memory ====");

        repeat (2) @(negedge clk);

        $display("-- read disabled returns 0, even though the memory is still unwritten --");
        addr_in = 32'h0; mem_read_en_in = 1'b0;
        #1;
        expect_rd(32'h00000000, 1, "mem_read_en = 0 -> read_data_out is 0");

        $display("-- basic store and load (incl. the last word, address 252) --");
        store(32'h00000000, 32'h11111111);
        store(32'h00000004, 32'h22222222);
        store(32'h00000008, 32'hDEADBEEF);
        store(32'h000000FC, 32'h0000FFFF);
        load(32'h00000000, 32'h11111111, 1, "word 0");
        load(32'h00000004, 32'h22222222, 1, "word 1");
        load(32'h00000008, 32'hDEADBEEF, 1, "word 2");
        load(32'h000000FC, 32'h0000FFFF, 1, "word 63 (last)");
        expect_mem(0,  32'h11111111, "stored in array 'mem' (spec name)");
        expect_mem(63, 32'h0000FFFF, "last array entry");

        $display("-- all 64 words: write a distinct value to each, then read all back --");
        e0 = errors;
        for (i = 0; i < 64; i = i + 1)
            store(i * 4, (i * 32'h01010101) ^ 32'h5A5A1234);
        for (i = 0; i < 64; i = i + 1)
            load(i * 4, (i * 32'h01010101) ^ 32'h5A5A1234, 0, "sweep word");
        if (errors == e0) $display("  ok    64 words stored and read back, no aliasing between words");
        v5 = (5 * 32'h01010101) ^ 32'h5A5A1234;
        v7 = (7 * 32'h01010101) ^ 32'h5A5A1234;

        $display("-- byte offset addr_in[1:0] is ignored --");
        load(32'd20, v5, 1, "address 20 (offset 0)");
        load(32'd21, v5, 1, "address 21 (offset 1)");
        load(32'd22, v5, 1, "address 22 (offset 2)");
        load(32'd23, v5, 1, "address 23 (offset 3)");

        $display("-- upper address bits addr_in[31:8] are ignored --");
        load(32'h00000114, v5, 1, "address 0x114 aliases word 5");
        load(32'hFFFFFF14, v5, 1, "address 0xFFFFFF14 aliases word 5");
        store(32'h00000208, 32'hA1A1A1A1);
        load(32'h00000008, 32'hA1A1A1A1, 1, "store via 0x208, load via 0x008");
        expect_mem(2, 32'hA1A1A1A1, "word 2 holds the aliased store");

        $display("-- mem_write_en = 0: nothing is written --");
        @(negedge clk);
        addr_in = 32'd28; write_data_in = 32'hDEADBEEF; mem_write_en_in = 1'b0; mem_read_en_in = 1'b1;
        repeat (3) @(negedge clk);
        expect_rd(v7, 1, "word 7 unchanged after 3 clocks, write disabled");

        $display("-- the write is synchronous: old data before the rising edge, new data after --");
        old9 = (9 * 32'h01010101) ^ 32'h5A5A1234;
        @(negedge clk);
        addr_in = 32'd36; write_data_in = 32'hFEEDC0DE; mem_write_en_in = 1'b1; mem_read_en_in = 1'b1;
        #4;   // 1 ns before the rising edge
        expect_rd(old9, 1, "1 ns before the rising edge: still old data");
        #2;   // 1 ns after the rising edge
        expect_rd(32'hFEEDC0DE, 1, "1 ns after the rising edge: new data");
        @(negedge clk);
        mem_write_en_in = 1'b0;

        $display("-- mem_read_en gates the read (combinational) --");
        mem_read_en_in = 1'b0;
        #1;
        expect_rd(32'h00000000, 1, "read disabled although the word holds data");
        mem_read_en_in = 1'b1;
        #1;
        expect_rd(32'hFEEDC0DE, 1, "read enabled again");

        $display("-- overwriting a word, including with 0 and all ones --");
        store(32'd40, 32'h00000001);
        store(32'd40, 32'hFFFFFFFF);
        load(32'd40, 32'hFFFFFFFF, 1, "second store wins (all ones)");
        store(32'd40, 32'h00000000);
        load(32'd40, 32'h00000000, 1, "storing 0 reads back 0 (not X)");

        $display("-- preload by hierarchical access (as the spec allows) --");
        dut.mem[20] = 32'hCAFEBABE;
        load(32'd80, 32'hCAFEBABE, 1, "dut.mem[20] preloaded, read at address 80");

        $display("-- parameter ADDR_BITS = 2 (4-word memory) --");
        store(32'd0,  32'h0A0A0A0A);
        store(32'd16, 32'h0B0B0B0B);   // 16 >> 2 = 4 -> wraps to word 0 in a 4-word memory
        load(32'd0, 32'h0A0A0A0A, 1, "64-word memory: address 0 keeps its data");
        expect_small(32'h0B0B0B0B, "4-word memory: address 16 aliases word 0");

        $display("");
        if (errors == 0) $display("PASS  tb_data_memory  (%0d checks, 0 errors)", checks);
        else             $display("FAIL  tb_data_memory  (%0d of %0d checks failed)", errors, checks);
        $finish;
    end

    // Safety net: stop a hung simulation
    initial begin
        #200000;
        $display("FAIL  tb_data_memory  (timeout)");
        $finish;
    end

endmodule
