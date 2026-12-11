// Testbench for ex_mem_register : reset, capture, hold, per-bit control check.
`timescale 1ns/1ps
module tb_ex_mem_register;
    reg         clk, rst;
    reg  [31:0] alu_res, st_data;
    reg  [4:0]  rd;
    reg         mr, mw, rw, m2r;
    wire [31:0] o_alu, o_st;
    wire [4:0]  o_rd;
    wire        o_mr, o_mw, o_rw, o_m2r;
    integer errors, i;

    ex_mem_register dut (
        .clk(clk), .rst(rst),
        .alu_result_in(alu_res), .store_data_in(st_data), .rd_in(rd),
        .mem_read_en_in(mr), .mem_write_en_in(mw),
        .reg_write_en_in(rw), .mem_to_reg_sel_in(m2r),
        .alu_result_out(o_alu), .store_data_out(o_st), .rd_out(o_rd),
        .mem_read_en_out(o_mr), .mem_write_en_out(o_mw),
        .reg_write_en_out(o_rw), .mem_to_reg_sel_out(o_m2r));

    initial clk = 0;
    always #5 clk = ~clk;

    task expect_all;
        input [31:0] e_alu, e_st; input [4:0] e_rd; input e_mr, e_mw, e_rw, e_m2r;
        input [255:0] name;
        begin
            if ({o_alu,o_st,o_rd,o_mr,o_mw,o_rw,o_m2r} !== {e_alu,e_st,e_rd,e_mr,e_mw,e_rw,e_m2r}) begin
                errors = errors + 1;
                $display("FAIL %0s @%0t: got alu=%h st=%h rd=%0d mr=%b mw=%b rw=%b m2r=%b",
                         name, $time, o_alu,o_st,o_rd,o_mr,o_mw,o_rw,o_m2r);
                $display("     expected  alu=%h st=%h rd=%0d mr=%b mw=%b rw=%b m2r=%b",
                         e_alu,e_st,e_rd,e_mr,e_mw,e_rw,e_m2r);
            end
        end
    endtask

    initial begin
        $dumpfile("sim/m3/tb_ex_mem_register.vcd"); $dumpvars(0, tb_ex_mem_register);
        errors = 0;
        rst = 1; alu_res = 32'hFFFFFFFF; st_data = 32'hFFFFFFFF; rd = 5'h1F;
        mr = 1; mw = 1; rw = 1; m2r = 1;

        @(posedge clk); #1;
        expect_all(0,0,0, 0,0,0,0, "reset");

        rst = 0;
        alu_res = 32'h00000008; st_data = 32'h0000ABCD; rd = 5'd3;
        mr = 0; mw = 1; rw = 0; m2r = 0;            // looks like SW
        #2; expect_all(0,0,0, 0,0,0,0, "no change before edge");
        @(posedge clk); #1;
        expect_all(32'h8, 32'hABCD, 5'd3, 0,1,0,0, "capture SW");

        alu_res = 32'h12345678; st_data = 32'h0; rd = 5'd5;
        mr = 1; mw = 0; rw = 1; m2r = 1;            // looks like LW
        #3; expect_all(32'h8, 32'hABCD, 5'd3, 0,1,0,0, "hold between edges");
        @(posedge clk); #1;
        expect_all(32'h12345678, 32'h0, 5'd5, 1,0,1,1, "capture LW");

        rst = 1; @(posedge clk); #1;
        expect_all(0,0,0, 0,0,0,0, "mid-run reset");
        rst = 0;

        for (i = 0; i < 4; i = i + 1) begin
            alu_res = 0; st_data = 0; rd = 0;
            mr = (i==0); mw = (i==1); rw = (i==2); m2r = (i==3);
            @(posedge clk); #1;
            expect_all(0,0,0, (i==0),(i==1),(i==2),(i==3), "one-hot control");
        end

        for (i = 0; i < 200; i = i + 1) begin
            alu_res = $random; st_data = $random; rd = $random;
            {mr, mw, rw, m2r} = $random;
            @(posedge clk); #1;
            expect_all(alu_res, st_data, rd, mr, mw, rw, m2r, "random");
        end

        if (errors == 0) $display("tb_ex_mem_register: PASS"); else $display("tb_ex_mem_register: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
