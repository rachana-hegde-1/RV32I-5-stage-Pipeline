// Testbench for id_ex_register : reset, capture on rising edge, no change
// between edges, reset after data, every field distinct so a swapped wire shows.
`timescale 1ns/1ps
module tb_id_ex_register;
    reg         clk, rst;
    reg  [31:0] rs1_d, rs2_d, imm;
    reg  [4:0]  rd;
    reg  [3:0]  actl;
    reg         src, mr, mw, rw, m2r;
    wire [31:0] o_rs1, o_rs2, o_imm;
    wire [4:0]  o_rd;
    wire [3:0]  o_actl;
    wire        o_src, o_mr, o_mw, o_rw, o_m2r;
    integer errors, i;

    id_ex_register dut (
        .clk(clk), .rst(rst),
        .rs1_data_in(rs1_d), .rs2_data_in(rs2_d), .immediate_in(imm),
        .rd_in(rd), .alu_control_in(actl),
        .alu_src_sel_in(src), .mem_read_en_in(mr), .mem_write_en_in(mw),
        .reg_write_en_in(rw), .mem_to_reg_sel_in(m2r),
        .rs1_data_out(o_rs1), .rs2_data_out(o_rs2), .immediate_out(o_imm),
        .rd_out(o_rd), .alu_control_out(o_actl),
        .alu_src_sel_out(o_src), .mem_read_en_out(o_mr), .mem_write_en_out(o_mw),
        .reg_write_en_out(o_rw), .mem_to_reg_sel_out(o_m2r));

    initial clk = 0;
    always #5 clk = ~clk;

    task expect_all;
        input [31:0] e_rs1, e_rs2, e_imm; input [4:0] e_rd; input [3:0] e_actl;
        input e_src, e_mr, e_mw, e_rw, e_m2r; input [255:0] name;
        begin
            if ({o_rs1,o_rs2,o_imm,o_rd,o_actl,o_src,o_mr,o_mw,o_rw,o_m2r} !==
                {e_rs1,e_rs2,e_imm,e_rd,e_actl,e_src,e_mr,e_mw,e_rw,e_m2r}) begin
                errors = errors + 1;
                $display("FAIL %0s @%0t: got rs1=%h rs2=%h imm=%h rd=%0d actl=%b src=%b mr=%b mw=%b rw=%b m2r=%b",
                    name, $time, o_rs1,o_rs2,o_imm,o_rd,o_actl,o_src,o_mr,o_mw,o_rw,o_m2r);
                $display("     expected  rs1=%h rs2=%h imm=%h rd=%0d actl=%b src=%b mr=%b mw=%b rw=%b m2r=%b",
                    e_rs1,e_rs2,e_imm,e_rd,e_actl,e_src,e_mr,e_mw,e_rw,e_m2r);
            end
        end
    endtask

    initial begin
        $dumpfile("sim/m3/tb_id_ex_register.vcd"); $dumpvars(0, tb_id_ex_register);
        errors = 0;
        rst = 1; rs1_d = 32'hFFFFFFFF; rs2_d = 32'hFFFFFFFF; imm = 32'hFFFFFFFF;
        rd = 5'h1F; actl = 4'hF; src = 1; mr = 1; mw = 1; rw = 1; m2r = 1;

        // 1. reset clears everything even with all-ones on the inputs
        @(posedge clk); #1;
        expect_all(0,0,0,0,0, 0,0,0,0,0, "reset");

        // 2. release reset: values appear only after the next rising edge
        rst = 0;
        rs1_d = 32'h11111111; rs2_d = 32'h22222222; imm = 32'h33333333;
        rd = 5'd7; actl = 4'b0100; src = 1; mr = 0; mw = 1; rw = 0; m2r = 1;
        #2;  // before the edge: still cleared
        expect_all(0,0,0,0,0, 0,0,0,0,0, "no change before edge");
        @(posedge clk); #1;
        expect_all(32'h11111111,32'h22222222,32'h33333333, 5'd7, 4'b0100, 1,0,1,0,1, "capture 1");

        // 3. input changes mid-cycle must not leak through
        rs1_d = 32'hDEADBEEF; imm = 32'hCAFEF00D; rd = 5'd9; actl = 4'b0001;
        #3;
        expect_all(32'h11111111,32'h22222222,32'h33333333, 5'd7, 4'b0100, 1,0,1,0,1, "hold between edges");
        @(posedge clk); #1;
        expect_all(32'hDEADBEEF,32'h22222222,32'hCAFEF00D, 5'd9, 4'b0001, 1,0,1,0,1, "capture 2");

        // 4. reset in the middle clears again
        rst = 1; @(posedge clk); #1;
        expect_all(0,0,0,0,0, 0,0,0,0,0, "mid-run reset");
        rst = 0;

        // 5. each control bit individually (catches swapped wires)
        for (i = 0; i < 5; i = i + 1) begin
            rs1_d = 0; rs2_d = 0; imm = 0; rd = 0; actl = 0;
            src = (i==0); mr = (i==1); mw = (i==2); rw = (i==3); m2r = (i==4);
            @(posedge clk); #1;
            expect_all(0,0,0,0,0, (i==0),(i==1),(i==2),(i==3),(i==4), "one-hot control");
        end

        // 6. 200 random vectors
        for (i = 0; i < 200; i = i + 1) begin
            rs1_d = $random; rs2_d = $random; imm = $random; rd = $random; actl = $random;
            {src, mr, mw, rw, m2r} = $random;
            @(posedge clk); #1;
            expect_all(rs1_d,rs2_d,imm,rd,actl,src,mr,mw,rw,m2r, "random");
        end

        if (errors == 0) $display("tb_id_ex_register: PASS"); else $display("tb_id_ex_register: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
