`timescale 1ns/1ps
module tb_forwarding_mux;

    reg  [31:0] idex_data;
    reg  [31:0] exmem_data;
    reg  [31:0] memwb_data;
    reg  [1:0]  forward_sel;

    wire [31:0] forward_data;

    integer pass_count;
    integer fail_count;

    forwarding_mux uut (
        .idex_data_in(idex_data),
        .exmem_data_in(exmem_data),
        .memwb_data_in(memwb_data),
        .forward_sel_in(forward_sel),
        .forward_data_out(forward_data)
    );

    task check_result;
        input [1:0] sel;
        input [31:0] expected;
        input [255:0] test_name;

        begin
            forward_sel = sel;
            #10;

            if (forward_data === expected) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected=%h | Got=%h",
                         test_name, expected, forward_data);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        pass_count = 0;
        fail_count = 0;

        // First set of input values
        idex_data  = 32'h11111111;
        exmem_data = 32'h22222222;
        memwb_data = 32'h33333333;

        check_result(2'b00, 32'h11111111,
                     "Select ID/EX data");

        check_result(2'b01, 32'h33333333,
                     "Select MEM/WB data");

        check_result(2'b10, 32'h22222222,
                     "Select EX/MEM data");

        check_result(2'b11, 32'h11111111,
                     "Default selection for 11");

        // Second set of input values
        idex_data  = 32'hFFFFFFFF;
        exmem_data = 32'h00000000;
        memwb_data = 32'h80000000;

        check_result(2'b00, 32'hFFFFFFFF,
                     "ID/EX selection with new data");

        check_result(2'b01, 32'h80000000,
                     "MEM/WB selection with new data");

        check_result(2'b10, 32'h00000000,
                     "EX/MEM selection with new data");

        check_result(2'b11, 32'hFFFFFFFF,
                     "Default selection with new data");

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
        $dumpfile("forwarding_mux.vcd");
        $dumpvars(0, tb_forwarding_mux);
    end

endmodule