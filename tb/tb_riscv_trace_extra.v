`timescale 1ns/1ps

module tb_riscv_trace;

    reg clk = 0;
    reg rst = 1;

    wire [31:0] debug_pc_out;
    wire [31:0] debug_writeback_data_out;

    integer trace_fd;
    integer cycle = 0;

    riscv_top dut (
        .clk(clk),
        .rst(rst),
        .debug_pc_out(debug_pc_out),
        .debug_writeback_data_out(debug_writeback_data_out)
    );

`ifndef GLS
    defparam dut.u_imem.INIT_FILE = "program/program_extra.hex";
`endif

    always #5 clk = ~clk;

    initial begin

`ifdef GLS
        trace_fd = $fopen("sim/gls_extra_trace.csv", "w");
`else
        trace_fd = $fopen("sim/rtl_extra_trace.csv", "w");
`endif

        if (trace_fd == 0) begin
            $display("ERROR: Could not open trace file");
            $finish;
        end

        $fdisplay(trace_fd, "cycle,pc,writeback_data");

        repeat (2) @(posedge clk);
        #1 rst = 0;

        repeat (40) begin
            @(posedge clk);
            #1;
            cycle = cycle + 1;

            $fdisplay(trace_fd, "%0d,%08h,%08h",
                      cycle, debug_pc_out, debug_writeback_data_out);
        end

        $fclose(trace_fd);
        $display("Trace generation complete.");
        $finish;
    end

endmodule

