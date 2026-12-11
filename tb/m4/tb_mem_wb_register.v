`timescale 1ns/1ps
// ============================================================================
// tb_mem_wb_register.v  --  testbench for mem_wb_register (M4, MEM/WB register)
//
// Spec (Section 2 and 6.4): every field x has ports x_in / x_out; the register
// updates on the RISING clk edge and clears to 0 when rst = 1 (synchronous,
// active-high). Fields: alu_result (32), mem_data (32), rd (5),
// reg_write_en (1), mem_to_reg_sel (1).
//
// Tests:  reset clears everything (reset beats data) | capture after reset |
//         outputs hold between clock edges | reset is SYNCHRONOUS | reset
//         priority over several cycles | rd 0..31 | walking ones on both data
//         fields | all control-bit combinations | 300 random cycles with
//         random resets, compared every cycle against a reference model
//
// Run from the project root:
//   mkdir -p sim
//   iverilog -g2001 -o sim/tb_mem_wb_register.vvp tb/M4/tb_mem_wb_register.v rtl/M4/mem_wb_register.v
//   vvp sim/tb_mem_wb_register.vvp | tee sim/tb_mem_wb_register.log
//   gtkwave sim/tb_mem_wb_register.vcd &
// ============================================================================
module tb_mem_wb_register;

    reg         clk = 1'b0;
    reg         rst = 1'b1;
    reg  [31:0] alu_result_in    = 32'd0;
    reg  [31:0] mem_data_in      = 32'd0;
    reg  [4:0]  rd_in            = 5'd0;
    reg         reg_write_en_in  = 1'b0;
    reg         mem_to_reg_sel_in = 1'b0;
    wire [31:0] alu_result_out, mem_data_out;
    wire [4:0]  rd_out;
    wire        reg_write_en_out, mem_to_reg_sel_out;

    wire [70:0] actual = {alu_result_out, mem_data_out, rd_out, reg_write_en_out, mem_to_reg_sel_out};
    reg  [70:0] model  = 71'bx;     // reference model: what the outputs must be
    reg         started = 1'b0;

    integer errors    = 0;
    integer checks    = 0;
    integer sb_cycles = 0;
    integer sb_errors = 0;
    integer e0;
    integer i;
    integer seed = 20261211;
    reg [31:0] ra, rm;
    reg [4:0]  rr;
    reg        rw, rt, rr_rst;

    // Rising edges at 5, 15, 25 ns ...   falling edges at 10, 20, 30 ns ...
    always #5 clk = ~clk;

    mem_wb_register dut (
        .clk(clk), .rst(rst),
        .alu_result_in(alu_result_in), .mem_data_in(mem_data_in), .rd_in(rd_in),
        .reg_write_en_in(reg_write_en_in), .mem_to_reg_sel_in(mem_to_reg_sel_in),
        .alu_result_out(alu_result_out), .mem_data_out(mem_data_out), .rd_out(rd_out),
        .reg_write_en_out(reg_write_en_out), .mem_to_reg_sel_out(mem_to_reg_sel_out));

    // ---- reference model + scoreboard (runs during the whole simulation) -------
    // Inputs only change at falling edges, so sampling them at the rising edge is race-free.
    always @(posedge clk) begin
        if (rst) model <= 71'b0;
        else     model <= {alu_result_in, mem_data_in, rd_in, reg_write_en_in, mem_to_reg_sel_in};
        started <= 1'b1;
    end

    always @(negedge clk) begin
        if (started) begin
            sb_cycles = sb_cycles + 1;
            if (actual !== model) begin
                sb_errors = sb_errors + 1;
                errors = errors + 1;
                $display("  FAIL  scoreboard at %0t ns: outputs %h, model expects %h", $time, actual, model);
            end
        end
    end

    // ---- helpers -----------------------------------------------------------
    task expect_out;                     // compare all five outputs with given values
        input [31:0]     a;
        input [31:0]     m;
        input [4:0]      r;
        input            w;
        input            t;
        input            verbose;
        input [8*48-1:0] name;
        begin
            checks = checks + 1;
            if (actual !== {a, m, r, w, t}) begin
                errors = errors + 1;
                $display("  FAIL  %0s : got alu=%h mem=%h rd=%0d wen=%b m2r=%b", name,
                         alu_result_out, mem_data_out, rd_out, reg_write_en_out, mem_to_reg_sel_out);
                $display("                  expected alu=%h mem=%h rd=%0d wen=%b m2r=%b", a, m, r, w, t);
            end else if (verbose)
                $display("  ok    %0s : alu=%h mem=%h rd=x%0d wen=%b m2r=%b", name, a, m, r, w, t);
        end
    endtask

    task drive;                          // change the inputs at a falling edge
        input [31:0] a;
        input [31:0] m;
        input [4:0]  r;
        input        w;
        input        t;
        begin
            @(negedge clk);
            alu_result_in = a; mem_data_in = m; rd_in = r;
            reg_write_en_in = w; mem_to_reg_sel_in = t;
        end
    endtask

    task capture;                        // drive, clock once, expect the outputs to equal the inputs
        input [31:0]     a;
        input [31:0]     m;
        input [4:0]      r;
        input            w;
        input            t;
        input            verbose;
        input [8*48-1:0] name;
        begin
            drive(a, m, r, w, t);
            @(posedge clk);
            #1;
            expect_out(a, m, r, w, t, verbose, name);
        end
    endtask

    // ---- test sequence -------------------------------------------------------
    initial begin
        $dumpfile("sim/m4/tb_mem_wb_register.vcd");
        $dumpvars(0, tb_mem_wb_register);
        $display("==== tb_mem_wb_register ====");

        $display("-- reset (rst = 1) clears every field, even with all-ones inputs --");
        @(negedge clk);
        alu_result_in = 32'hFFFFFFFF; mem_data_in = 32'hFFFFFFFF; rd_in = 5'h1F;
        reg_write_en_in = 1'b1; mem_to_reg_sel_in = 1'b1;
        @(posedge clk); #1;
        expect_out(32'h0, 32'h0, 5'd0, 1'b0, 1'b0, 1, "after 1 reset clock");
        @(posedge clk); #1;
        expect_out(32'h0, 32'h0, 5'd0, 1'b0, 1'b0, 1, "reset held 2nd clock");

        $display("-- release reset: the next rising edge captures the inputs --");
        drive(32'h12345678, 32'h9ABCDEF0, 5'd17, 1'b1, 1'b0);
        rst = 1'b0;
        @(posedge clk); #1;
        expect_out(32'h12345678, 32'h9ABCDEF0, 5'd17, 1'b1, 1'b0, 1, "capture after reset release");

        $display("-- outputs hold between clock edges --");
        drive(32'hAAAAAAAA, 32'h55555555, 5'd3, 1'b0, 1'b1);
        #4;   // 1 ns before the rising edge
        expect_out(32'h12345678, 32'h9ABCDEF0, 5'd17, 1'b1, 1'b0, 1, "inputs changed, outputs still old");
        @(posedge clk); #1;
        expect_out(32'hAAAAAAAA, 32'h55555555, 5'd3, 1'b0, 1'b1, 1, "new values after the edge");

        $display("-- reset is synchronous (no effect before the clock edge) --");
        @(negedge clk);
        rst = 1'b1;
        #4;   // 1 ns before the rising edge
        expect_out(32'hAAAAAAAA, 32'h55555555, 5'd3, 1'b0, 1'b1, 1, "rst raised, outputs not cleared yet");
        @(posedge clk); #1;
        expect_out(32'h0, 32'h0, 5'd0, 1'b0, 1'b0, 1, "cleared at the rising edge");
        @(negedge clk);
        rst = 1'b0;
        @(posedge clk); #1;
        expect_out(32'hAAAAAAAA, 32'h55555555, 5'd3, 1'b0, 1'b1, 1, "first edge after release captures inputs");

        $display("-- reset has priority over new data for several cycles --");
        e0 = errors;
        @(negedge clk);
        rst = 1'b1;
        for (i = 0; i < 4; i = i + 1) begin
            alu_result_in = 32'hF0F0F0F0 + i; mem_data_in = 32'h0F0F0F0F + i; rd_in = 5'd9 + i;
            reg_write_en_in = 1'b1; mem_to_reg_sel_in = 1'b1;
            @(posedge clk); #1;
            expect_out(32'h0, 32'h0, 5'd0, 1'b0, 1'b0, 0, "held in reset, inputs changing");
            @(negedge clk);
        end
        rst = 1'b0;
        if (errors == e0) $display("  ok    outputs stayed 0 for 4 reset cycles while the inputs changed");

        $display("-- rd takes every value 0..31 --");
        e0 = errors;
        for (i = 0; i < 32; i = i + 1)
            capture(32'hC0FFEE00 | i, 32'h0BADF00D ^ i, i[4:0], i[0], ~i[0], 0, "rd sweep");
        if (errors == e0) $display("  ok    rd = 0..31 all pass through (with other fields varying)");

        $display("-- walking ones on alu_result and mem_data (each checked against the other field) --");
        e0 = errors;
        for (i = 0; i < 32; i = i + 1) begin
            capture(32'b1 << i, ~(32'b1 << i), 5'd1,  1'b0, 1'b1, 0, "walking one on alu_result");
            capture(~(32'b1 << i), 32'b1 << i, 5'd30, 1'b1, 1'b0, 0, "walking one on mem_data");
        end
        if (errors == e0) $display("  ok    64 captures: every bit of both 32-bit fields passes");

        $display("-- all four reg_write_en / mem_to_reg_sel combinations --");
        capture(32'h00000001, 32'h00000002, 5'd4, 1'b0, 1'b0, 1, "wen=0 m2r=0");
        capture(32'h00000001, 32'h00000002, 5'd4, 1'b0, 1'b1, 1, "wen=0 m2r=1");
        capture(32'h00000001, 32'h00000002, 5'd4, 1'b1, 1'b0, 1, "wen=1 m2r=0");
        capture(32'h00000001, 32'h00000002, 5'd4, 1'b1, 1'b1, 1, "wen=1 m2r=1");

        $display("-- 300 random cycles with random resets (scoreboard compares every cycle) --");
        e0 = sb_errors;
        for (i = 0; i < 300; i = i + 1) begin
            @(negedge clk);
            ra = $random(seed); rm = $random(seed); rr = $random(seed);
            rw = $random(seed); rt = $random(seed);
            rr_rst = ({$random(seed)} % 12 == 0);
            alu_result_in = ra; mem_data_in = rm; rd_in = rr;
            reg_write_en_in = rw; mem_to_reg_sel_in = rt; rst = rr_rst;
        end
        @(negedge clk);
        rst = 1'b0;
        @(negedge clk);
        if (sb_errors == e0) $display("  ok    random stream matches the reference model");

        $display("");
        $display("scoreboard: %0d cycles compared against the reference model, %0d mismatches", sb_cycles, sb_errors);
        if (errors == 0) $display("PASS  tb_mem_wb_register  (%0d directed checks + %0d scoreboard cycles, 0 errors)", checks, sb_cycles);
        else             $display("FAIL  tb_mem_wb_register  (%0d error(s))", errors);
        $finish;
    end

    // Safety net: stop a hung simulation
    initial begin
        #200000;
        $display("FAIL  tb_mem_wb_register  (timeout)");
        $finish;
    end

endmodule
