
`timescale 1ns/1ps

module tb_riscv_gls;

    reg clk;
    reg rst;

    wire [31:0] debug_pc_out;
    wire [31:0] debug_writeback_data_out;

    riscv_top dut (
        .clk(clk),
        .rst(rst),
        .debug_pc_out(debug_pc_out),
        .debug_writeback_data_out(debug_writeback_data_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;

        $dumpfile("sim/tb_riscv_gls.vcd");
        $dumpvars(0, tb_riscv_gls);

        repeat (2) @(posedge clk);
        #1 rst = 0;

        repeat (50) begin
            @(posedge clk);
            #1;
            $display("Time=%0t | PC=%h | Writeback=%h",
                     $time, debug_pc_out, debug_writeback_data_out);
        end

        $finish;
    end

endmodule
