`timescale 1ns/1ps
module tb_forwarding_unit;
    reg  [4:0] idex_rs1;
    reg  [4:0] idex_rs2;

    reg  [4:0] exmem_rd;
    reg        exmem_reg_write;
    reg        exmem_mem_read;

    reg  [4:0] memwb_rd;
    reg        memwb_reg_write;

    wire [1:0] forward_a;
    wire [1:0] forward_b;

    integer pass_count;
    integer fail_count;

    forwarding_unit uut (
        .idex_rs1(idex_rs1),
        .idex_rs2(idex_rs2),

        .exmem_rd(exmem_rd),
        .exmem_reg_write(exmem_reg_write),
        .exmem_mem_read(exmem_mem_read),

        .memwb_rd(memwb_rd),
        .memwb_reg_write(memwb_reg_write),

        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    task check_result;
        input [1:0] expected_a;
        input [1:0] expected_b;
        input [255:0] test_name;

        begin
            #10;

            if (forward_a === expected_a &&
                forward_b === expected_b) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected A=%b B=%b | Got A=%b B=%b",
                         test_name, expected_a, expected_b,
                         forward_a, forward_b);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        pass_count = 0;
        fail_count = 0;

        // Initialize all inputs
        idex_rs1 = 5'd1;
        idex_rs2 = 5'd2;

        exmem_rd = 5'd0;
        exmem_reg_write = 0;
        exmem_mem_read = 0;

        memwb_rd = 5'd0;
        memwb_reg_write = 0;

        // 1. No forwarding required
        check_result(2'b00, 2'b00,
                     "No forwarding required");

        // 2. EX/MEM to RS1
        exmem_rd = 5'd1;
        exmem_reg_write = 1;
        check_result(2'b10, 2'b00,
                     "EX/MEM to RS1");

        // 3. EX/MEM to RS2
        idex_rs2 = 5'd1;
        check_result(2'b10, 2'b10,
                     "EX/MEM to RS2");

        // 4. MEM/WB to RS1
        exmem_reg_write = 0;
        memwb_rd = 5'd1;
        memwb_reg_write = 1;
        idex_rs2 = 5'd2;
        check_result(2'b01, 2'b00,
                     "MEM/WB to RS1");

        // 5. MEM/WB to RS2
        idex_rs1 = 5'd2;
        idex_rs2 = 5'd1;
        check_result(2'b00, 2'b01,
                     "MEM/WB to RS2");

       // 6. EX/MEM priority over MEM/WB
       exmem_reg_write = 1;
       memwb_reg_write = 1;
       exmem_rd = 5'd1;
       memwb_rd = 5'd2;
       idex_rs1 = 5'd1;
       idex_rs2 = 5'd2;
       check_result(2'b10, 2'b01,
             "EX/MEM priority over MEM/WB");
        // 7. Ignore x0 destination
        exmem_rd = 5'd0;
        memwb_rd = 5'd0;
        check_result(2'b00, 2'b00,
                     "Ignore x0 destination");

        // 8. No forwarding when writes disabled
        exmem_rd = 5'd1;
        memwb_rd = 5'd1;
        exmem_reg_write = 0;
        memwb_reg_write = 0;
        check_result(2'b00, 2'b00,
                     "No forwarding when writes disabled");

        // 9. Simultaneous EX/MEM and MEM/WB forwarding
        exmem_reg_write = 1;
        memwb_reg_write = 1;
        exmem_rd = 5'd1;
        memwb_rd = 5'd2;
        idex_rs1 = 5'd1;
        idex_rs2 = 5'd2;
        check_result(2'b10, 2'b01,
                     "Simultaneous EX/MEM and MEM/WB forwarding");

        // 10. EX/MEM load must not forward to RS1
        exmem_mem_read = 1;
        memwb_reg_write = 0;
        idex_rs1 = 5'd1;
        idex_rs2 = 5'd2;
        check_result(2'b00, 2'b00,
                     "Exclude EX/MEM load from RS1 forwarding");

        // 11. EX/MEM load must not forward to RS2
        idex_rs1 = 5'd2;
        idex_rs2 = 5'd1;
        check_result(2'b00, 2'b00,
                     "Exclude EX/MEM load from RS2 forwarding");

        // 12. MEM/WB fallback when EX/MEM is a load
        memwb_rd = 5'd1;
        memwb_reg_write = 1;
        idex_rs1 = 5'd1;
        idex_rs2 = 5'd2;
        check_result(2'b01, 2'b00,
                     "MEM/WB fallback when EX/MEM is a load");

        // 13. EX/MEM non-load forwarding still works
        exmem_mem_read = 0;
        check_result(2'b10, 2'b00,
                     "EX/MEM non-load forwarding");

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
        $dumpfile("forwarding_unit.vcd");
        $dumpvars(0, tb_forwarding_unit);
    end

endmodule