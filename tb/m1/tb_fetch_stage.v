`timescale 1ns/1ps

module tb_fetch_stage;

    reg         clk, rst;
    wire [31:0] pc_out, next_pc_out, instruction_out;
    wire [31:0] ifid_pc_out, ifid_instruction_out;

    program_counter    u_pc     (.clk(clk), .rst(rst), .write_en_in(1'b1), .next_pc_in(next_pc_out), .pc_out(pc_out));
    pc_adder           u_pc_adder (.pc_in(pc_out), .next_pc_out(next_pc_out));
    instruction_memory #(.INIT_FILE("program/program.hex")) u_imem   (.pc_in(pc_out), .instruction_out(instruction_out));
    if_id_register     u_if_id  (.clk(clk), .rst(rst), .write_en_in(1'b1),
                                 .pc_in(pc_out), .instruction_in(instruction_out),
                                 .pc_out(ifid_pc_out), .instruction_out(ifid_instruction_out));

    initial clk = 1'b0;
    always  #5 clk = ~clk;

    reg [31:0] expected [0:63];
    integer    i, k, errors;

    initial begin
        $dumpfile("sim/m1/tb_fetch_stage.vcd");
        $dumpvars(0, tb_fetch_stage);
        errors = 0;
        for (i = 0; i < 64; i = i + 1) expected[i] = 32'h00000013;
        $readmemh("program/program.hex", expected);

        rst = 1'b1;
        repeat (2) @(posedge clk);
        #1;
        if (pc_out !== 32'h0 || ifid_instruction_out !== 32'h0) begin
            $display("FAIL: not cleared by reset"); errors = errors + 1;
        end else $display("ok   reset: pc=0, IF/ID bubble");

        @(negedge clk); rst = 1'b0;

        for (k = 1; k <= 20; k = k + 1) begin
            @(posedge clk); #1;
            if (pc_out !== 4*k || ifid_pc_out !== 4*(k-1) ||
                ifid_instruction_out !== expected[k-1]) begin
                $display("FAIL cycle %0d: pc=%0d (exp %0d) ifid_pc=%0d (exp %0d) ins=%h (exp %h)",
                         k, pc_out, 4*k, ifid_pc_out, 4*(k-1), ifid_instruction_out, expected[k-1]);
                errors = errors + 1;
            end else
                $display("ok   cycle %2d: pc=%3d  IF/ID holds word %2d = %h",
                         k, pc_out, k-1, ifid_instruction_out);
        end

        if (errors == 0) $display("PASS: tb_fetch_stage");
        else             $display("FAIL: tb_fetch_stage (%0d errors)", errors);
        $finish;
    end

endmodule
