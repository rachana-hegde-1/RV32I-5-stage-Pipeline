`timescale 1ns/1ps
module tb_id_ex_register;

    reg clk, rst, bubble_in;

    reg [31:0] rs1_data_in, rs2_data_in, immediate_in;
    reg [4:0] rs1_addr_in, rs2_addr_in, rd_in;
    reg [3:0] alu_control_in;

    reg alu_src_sel_in, mem_read_en_in, mem_write_en_in;
    reg reg_write_en_in, mem_to_reg_sel_in;

    wire [31:0] rs1_data_out, rs2_data_out, immediate_out;
    wire [4:0] rs1_addr_out, rs2_addr_out, rd_out;
    wire [3:0] alu_control_out;

    wire alu_src_sel_out, mem_read_en_out, mem_write_en_out;
    wire reg_write_en_out, mem_to_reg_sel_out;

    integer pass_count = 0;
    integer fail_count = 0;

    id_ex_register uut (
        .clk(clk),
        .rst(rst),
        .bubble_in(bubble_in),

        .rs1_data_in(rs1_data_in),
        .rs2_data_in(rs2_data_in),
        .immediate_in(immediate_in),

        .rs1_addr_in(rs1_addr_in),
        .rs2_addr_in(rs2_addr_in),

        .rd_in(rd_in),
        .alu_control_in(alu_control_in),

        .alu_src_sel_in(alu_src_sel_in),
        .mem_read_en_in(mem_read_en_in),
        .mem_write_en_in(mem_write_en_in),
        .reg_write_en_in(reg_write_en_in),
        .mem_to_reg_sel_in(mem_to_reg_sel_in),

        .rs1_data_out(rs1_data_out),
        .rs2_data_out(rs2_data_out),
        .immediate_out(immediate_out),

        .rs1_addr_out(rs1_addr_out),
        .rs2_addr_out(rs2_addr_out),

        .rd_out(rd_out),
        .alu_control_out(alu_control_out),

        .alu_src_sel_out(alu_src_sel_out),
        .mem_read_en_out(mem_read_en_out),
        .mem_write_en_out(mem_write_en_out),
        .reg_write_en_out(reg_write_en_out),
        .mem_to_reg_sel_out(mem_to_reg_sel_out)
    );

    always #5 clk = ~clk;

    task check;
        input condition;
        input [8*64-1:0] test_name;
        begin
            if (condition === 1'b1) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: %0s", test_name);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        bubble_in = 0;

        rs1_data_in = 0;
        rs2_data_in = 0;
        immediate_in = 0;
        rs1_addr_in = 0;
        rs2_addr_in = 0;
        rd_in = 0;
        alu_control_in = 0;

        alu_src_sel_in = 0;
        mem_read_en_in = 0;
        mem_write_en_in = 0;
        reg_write_en_in = 0;
        mem_to_reg_sel_in = 0;

        // 1. Reset
        @(posedge clk);
        #1;
        check(
            rs1_data_out == 0 &&
            rs2_data_out == 0 &&
            immediate_out == 0 &&
            rs1_addr_out == 0 &&
            rs2_addr_out == 0 &&
            rd_out == 0 &&
            alu_control_out == 0 &&
            alu_src_sel_out == 0 &&
            mem_read_en_out == 0 &&
            mem_write_en_out == 0 &&
            reg_write_en_out == 0 &&
            mem_to_reg_sel_out == 0,
            "Reset clears all outputs"
        );

        // 2. Load input values
        @(negedge clk);
        rst = 0;

        rs1_data_in = 32'h12345678;
        rs2_data_in = 32'h87654321;
        immediate_in = 32'h00000010;

        rs1_addr_in = 5'd5;
        rs2_addr_in = 5'd10;
        rd_in = 5'd15;

        alu_control_in = 4'b0010;

        alu_src_sel_in = 1;
        mem_read_en_in = 0;
        mem_write_en_in = 1;
        reg_write_en_in = 1;
        mem_to_reg_sel_in = 0;

        @(posedge clk);
        #1;

        check(
            rs1_addr_out == 5'd5 &&
            rs2_addr_out == 5'd10,
            "RS1 and RS2 addresses propagate"
        );

        check(
            rs1_data_out == 32'h12345678 &&
            rs2_data_out == 32'h87654321 &&
            immediate_out == 32'h00000010,
            "Data and immediate propagate"
        );

        check(
            rd_out == 5'd15 &&
            alu_control_out == 4'b0010,
            "Destination and ALU control propagate"
        );

        check(
            alu_src_sel_out == 1 &&
            mem_read_en_out == 0 &&
            mem_write_en_out == 1 &&
            reg_write_en_out == 1 &&
            mem_to_reg_sel_out == 0,
            "Control signals propagate"
        );

        // 3. Change inputs between clock edges
        @(negedge clk);
        rs1_addr_in = 5'd20;
        rs2_addr_in = 5'd25;

        #1;
        check(
            rs1_addr_out == 5'd5 &&
            rs2_addr_out == 5'd10,
            "Outputs hold between clock edges"
        );

        // 4. Verify new addresses are captured
        @(posedge clk);
        #1;
        check(
            rs1_addr_out == 5'd20 &&
            rs2_addr_out == 5'd25,
            "New source addresses captured"
        );

        // 5. Verify that bubble_in clears the entire pipeline register.
        @(negedge clk);
        bubble_in = 1;

        @(posedge clk);
        #1;

        check(
            rs1_data_out == 0 &&
            rs2_data_out == 0 &&
            immediate_out == 0 &&
            rs1_addr_out == 0 &&
            rs2_addr_out == 0 &&
            rd_out == 0 &&
            alu_control_out == 0 &&
            alu_src_sel_out == 0 &&
            mem_read_en_out == 0 &&
            mem_write_en_out == 0 &&
            reg_write_en_out == 0 &&
            mem_to_reg_sel_out == 0,
            "Bubble clears all data and control outputs"
        );

        @(negedge clk);
        bubble_in = 0;
        $display("TEST SUMMARY");
        $display("Passed: %0d", pass_count);
        $display("Failed: %0d", fail_count);

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

    initial begin
        $dumpfile("id_ex_register.vcd");
        $dumpvars(0, tb_id_ex_register);
    end

endmodule
