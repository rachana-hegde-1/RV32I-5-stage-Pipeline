// Testbench for alu_input_select : both select values, directed + random.
`timescale 1ns/1ps
module tb_alu_input_select;
    reg  [31:0] rs2, imm;
    reg         sel;
    wire [31:0] y;
    integer errors, i;

    alu_input_select dut (.rs2_data_in(rs2), .immediate_in(imm),
                          .alu_src_sel_in(sel), .alu_operand_b_out(y));

    task check;
        input [31:0] r, m; input s;
        begin
            rs2 = r; imm = m; sel = s; #1;
            if (y !== (s ? m : r)) begin
                errors = errors + 1;
                $display("FAIL: rs2=%h imm=%h sel=%b -> y=%h (expected %h)", r, m, s, y, (s ? m : r));
            end
        end
    endtask

    initial begin
        $dumpfile("sim/m3/tb_alu_input_select.vcd"); $dumpvars(0, tb_alu_input_select);
        errors = 0;
        check(32'hAAAA0001, 32'h0000BBBB, 1'b0);   // R-type -> rs2
        check(32'hAAAA0001, 32'h0000BBBB, 1'b1);   // I/S    -> immediate
        check(32'h00000000, 32'hFFFFFFFF, 1'b0);
        check(32'h00000000, 32'hFFFFFFFF, 1'b1);
        check(32'hFFFFFFFF, 32'h00000000, 1'b0);
        check(32'hFFFFFFFF, 32'h00000000, 1'b1);
        for (i = 0; i < 500; i = i + 1) check($random, $random, $random);
        // glitch-free change of select with inputs held
        rs2 = 32'h11111111; imm = 32'h22222222;
        sel = 0; #1; sel = 1; #1; sel = 0; #1;
        if (y !== 32'h11111111) begin errors = errors + 1; $display("FAIL: select toggle"); end

        if (errors == 0) $display("tb_alu_input_select: PASS"); else $display("tb_alu_input_select: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
