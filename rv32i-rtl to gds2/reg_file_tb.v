`timescale 1ns/1ps
module tb_register_file;
    reg clk;
    reg rst;

    reg [4:0] rs1_addr_in;
    reg [4:0] rs2_addr_in;

    reg [4:0] rd_addr_in;
    reg [31:0] rd_data_in;

    reg reg_write_en_in;

    wire [31:0] rs1_data_out;
    wire [31:0] rs2_data_out;

    register_file DUT (
        .clk(clk),
        .rst(rst),

        .rs1_addr_in(rs1_addr_in),
        .rs2_addr_in(rs2_addr_in),

        .rd_addr_in(rd_addr_in),
        .rd_data_in(rd_data_in),

        .reg_write_en_in(reg_write_en_in),

        .rs1_data_out(rs1_data_out),
        .rs2_data_out(rs2_data_out)
    );
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;

        rs1_addr_in = 0;
        rs2_addr_in = 0;

        rd_addr_in = 0;
        rd_data_in = 0;

        reg_write_en_in = 0;

        // TEST 1: RESET

        @(negedge clk);
        rst = 1;

        @(negedge clk);
        rst = 0;

        $display("RESET COMPLETE");

        // TEST 2: WRITE x1

        rd_addr_in = 5'd1;
        rd_data_in = 32'h12345678;
        reg_write_en_in = 1;

        @(posedge clk);
        #1;

        reg_write_en_in = 0;

        rs1_addr_in = 5'd1;

        #1;

        if (rs1_data_out == 32'h12345678)
            $display("PASS: WRITE x1");

        else
            $display("FAIL: WRITE x1");

        // TEST 3: WRITE x2

        @(negedge clk);

        rd_addr_in = 5'd2;
        rd_data_in = 32'hABCDEF12;
        reg_write_en_in = 1;

        @(posedge clk);
        #1;

        reg_write_en_in = 0;

        rs2_addr_in = 5'd2;

        #1;

        if (rs2_data_out == 32'hABCDEF12)
            $display("PASS: WRITE x2");

        else
            $display("FAIL: WRITE x2");

        // TEST 4: TWO SIMULTANEOUS READ PORTS

        rs1_addr_in = 5'd1;
        rs2_addr_in = 5'd2;

        #1;

        if (rs1_data_out == 32'h12345678 &&
            rs2_data_out == 32'hABCDEF12)

            $display("PASS: DUAL READ PORTS");

        else
            $display("FAIL: DUAL READ PORTS");

        // TEST 5: x0 MUST ALWAYS BE ZERO

        @(negedge clk);

        rd_addr_in = 5'd0;
        rd_data_in = 32'hFFFFFFFF;
        reg_write_en_in = 1;

        @(posedge clk);
        #1;

        reg_write_en_in = 0;

        rs1_addr_in = 5'd0;

        #1;

        if (rs1_data_out == 32'd0)
            $display("PASS: x0 HARDWIRED ZERO");

        else
            $display("FAIL: x0 HARDWIRED ZERO");

        // TEST 6: WRITE ENABLE DISABLED

        @(negedge clk);

        rd_addr_in = 5'd3;
        rd_data_in = 32'h55555555;
        reg_write_en_in = 0;

        @(posedge clk);
        #1;

        rs1_addr_in = 5'd3;

        #1;

        if (rs1_data_out === 32'd0)
            $display("PASS: WRITE ENABLE CONTROL");

        else
            $display("FAIL: WRITE ENABLE CONTROL");

        $display("REGISTER FILE TEST COMPLETE");
        $finish;

    end

endmodule