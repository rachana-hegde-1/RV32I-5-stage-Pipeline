`timescale 1ns/1ps
module tb_pc_if_id_hold;
    reg clk, rst, pc_we, ifid_we;
    reg [31:0] next_pc, pc_in, ins_in;
    wire [31:0] pc_out, ifid_pc, ifid_ins;
    integer errors;

    program_counter u_pc (.clk(clk), .rst(rst), .write_en_in(pc_we), .next_pc_in(next_pc), .pc_out(pc_out));
    if_id_register  u_if (.clk(clk), .rst(rst), .write_en_in(ifid_we), .pc_in(pc_in), .instruction_in(ins_in),
                          .pc_out(ifid_pc), .instruction_out(ifid_ins));

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task chk(input [31:0] ep, input [31:0] eip, input [31:0] eins, input [127:0] label);
        begin
            if (pc_out !== ep || ifid_pc !== eip || ifid_ins !== eins) begin
                $display("FAIL %0s: pc=%h ifid_pc=%h ifid_ins=%h", label, pc_out, ifid_pc, ifid_ins);
                errors = errors + 1;
            end else $display("ok   %0s", label);
        end
    endtask

    initial begin
        $dumpfile("sim/m1/tb_pc_if_id_hold.vcd");
        $dumpvars(0, tb_pc_if_id_hold);
        errors = 0; rst = 1; pc_we = 1; ifid_we = 1; next_pc = 0; pc_in = 0; ins_in = 0;
        @(posedge clk); #1;
        @(negedge clk); rst = 0; next_pc = 32'h4; pc_in = 32'h0; ins_in = 32'hAAAA0001;
        @(posedge clk); #1; chk(32'h4, 32'h0, 32'hAAAA0001, "enabled: both load");
        @(negedge clk); pc_we = 0; ifid_we = 0; next_pc = 32'h8; pc_in = 32'h4; ins_in = 32'hBBBB0002;
        @(posedge clk); #1; chk(32'h4, 32'h0, 32'hAAAA0001, "disabled: both hold");
        @(posedge clk); #1; chk(32'h4, 32'h0, 32'hAAAA0001, "disabled: still hold");
        @(negedge clk); pc_we = 1; ifid_we = 1;
        @(posedge clk); #1; chk(32'h8, 32'h4, 32'hBBBB0002, "re-enabled: both load");
        @(negedge clk); pc_we = 0; ifid_we = 1; next_pc = 32'hC; pc_in = 32'h8; ins_in = 32'hCCCC0003;
        @(posedge clk); #1; chk(32'h8, 32'h8, 32'hCCCC0003, "PC held, IF/ID loads");
        @(negedge clk); pc_we = 0; ifid_we = 0; rst = 1;
        @(posedge clk); #1; chk(32'h0, 32'h0, 32'h0, "reset beats hold");
        if (errors == 0) $display("PASS: tb_pc_if_id_hold");
        else             $display("FAIL: tb_pc_if_id_hold (%0d errors)", errors);
        $finish;
    end
endmodule
