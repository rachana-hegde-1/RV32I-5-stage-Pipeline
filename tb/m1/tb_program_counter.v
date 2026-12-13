`timescale 1ns/1ps

module tb_program_counter;

    reg         clk;
    reg         rst;
    reg  [31:0] next_pc_in;
    wire [31:0] pc_out;
    integer     errors;

    program_counter dut (.clk(clk), .rst(rst), .write_en_in(1'b1), .next_pc_in(next_pc_in), .pc_out(pc_out));

    initial clk = 1'b0;
    always  #5 clk = ~clk;

    task check(input [31:0] expected, input [127:0] label);
        begin
            if (pc_out !== expected) begin
                $display("FAIL %0s: pc_out = %h, expected %h (t=%0t)", label, pc_out, expected, $time);
                errors = errors + 1;
            end else
                $display("ok   %0s: pc_out = %h", label, pc_out);
        end
    endtask

    initial begin
        $dumpfile("sim/m1/tb_program_counter.vcd");
        $dumpvars(0, tb_program_counter);
        errors = 0; rst = 1'b1; next_pc_in = 32'h0000_0004;

        @(posedge clk); #1;  check(32'h0, "after 1st reset edge ");
        @(posedge clk); #1;  check(32'h0, "after 2nd reset edge ");

        @(negedge clk); rst = 1'b0; next_pc_in = 32'h0000_0004;
        @(posedge clk); #1;  check(32'h4,  "load 4              ");
        @(negedge clk); next_pc_in = 32'h0000_0008;
        @(posedge clk); #1;  check(32'h8,  "load 8              ");
        @(negedge clk); next_pc_in = 32'h0000_00FC;
        @(posedge clk); #1;  check(32'hFC, "load 252            ");

        @(negedge clk); rst = 1'b1;
        @(posedge clk); #1;  check(32'h0,  "mid-run reset       ");

        if (errors == 0) $display("PASS: tb_program_counter");
        else             $display("FAIL: tb_program_counter (%0d errors)", errors);
        $finish;
    end

endmodule
