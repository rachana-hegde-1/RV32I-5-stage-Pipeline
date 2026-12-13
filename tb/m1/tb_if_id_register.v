`timescale 1ns/1ps

module tb_if_id_register;

    reg         clk, rst;
    reg  [31:0] pc_in, instruction_in;
    wire [31:0] pc_out, instruction_out;
    integer     errors;

    if_id_register dut (.clk(clk), .rst(rst), .write_en_in(1'b1),
                        .pc_in(pc_in), .instruction_in(instruction_in),
                        .pc_out(pc_out), .instruction_out(instruction_out));

    initial clk = 1'b0;
    always  #5 clk = ~clk;

    task check(input [31:0] exp_pc, input [31:0] exp_ins, input [159:0] label);
        begin
            if (pc_out !== exp_pc || instruction_out !== exp_ins) begin
                $display("FAIL %0s: pc=%h ins=%h expected pc=%h ins=%h",
                         label, pc_out, instruction_out, exp_pc, exp_ins);
                errors = errors + 1;
            end else
                $display("ok   %0s: pc=%h ins=%h", label, pc_out, instruction_out);
        end
    endtask

    initial begin
        $dumpfile("sim/m1/tb_if_id_register.vcd");
        $dumpvars(0, tb_if_id_register);
        errors = 0; rst = 1'b1; pc_in = 32'h0; instruction_in = 32'h0;

        @(posedge clk); #1; check(32'h0, 32'h0, "after reset            ");

        @(negedge clk); rst = 1'b0; pc_in = 32'h0; instruction_in = 32'h00500093;
        #2; check(32'h0, 32'h0, "inputs set, no edge yet");
        @(posedge clk); #1; check(32'h0, 32'h00500093, "captured word 0       ");

        @(negedge clk); pc_in = 32'h4; instruction_in = 32'h00300113;
        #2; check(32'h0, 32'h00500093, "holds until the edge  ");
        @(posedge clk); #1; check(32'h4, 32'h00300113, "captured word 1       ");

        @(negedge clk); rst = 1'b1;
        @(posedge clk); #1; check(32'h0, 32'h0, "reset clears          ");

        if (errors == 0) $display("PASS: tb_if_id_register");
        else             $display("FAIL: tb_if_id_register (%0d errors)", errors);
        $finish;
    end

endmodule
