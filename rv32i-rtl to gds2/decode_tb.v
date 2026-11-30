module tb_decode_stage;
    reg clk;
    reg rst;
    reg [31:0] instruction_in;
    reg wb_reg_write_en_in;
    reg [4:0] wb_rd_addr_in;
    reg [31:0] wb_rd_data_in;
    wire [6:0] opcode_out;
    wire [4:0] rd_out;
    wire [2:0] funct3_out;
    wire [4:0] rs1_out;
    wire [4:0] rs2_out;
    wire [6:0] funct7_out;
    wire [31:0] rs1_data_out;
    wire [31:0] rs2_data_out;
    wire [31:0] immediate_out;
    wire reg_write_en_out;
    wire alu_src_out;
    wire [1:0] alu_op_out;
    wire mem_read_en_out;
    wire mem_write_en_out;
    wire mem_to_reg_out;
    decode_stage DUT (
        .clk(clk),
        .rst(rst),
        .instruction_in(instruction_in),
        .wb_reg_write_en_in(wb_reg_write_en_in),
        .wb_rd_addr_in(wb_rd_addr_in),
        .wb_rd_data_in(wb_rd_data_in),
        .opcode_out(opcode_out),
        .rd_out(rd_out),
        .funct3_out(funct3_out),
        .rs1_out(rs1_out),
        .rs2_out(rs2_out),
        .funct7_out(funct7_out),
        .rs1_data_out(rs1_data_out),
        .rs2_data_out(rs2_data_out),
        .immediate_out(immediate_out),
        .reg_write_en_out(reg_write_en_out),
        .alu_src_out(alu_src_out),
        .alu_op_out(alu_op_out),
        .mem_read_en_out(mem_read_en_out),
        .mem_write_en_out(mem_write_en_out),
        .mem_to_reg_out(mem_to_reg_out)
    );

    always #5 clk = ~clk;
    initial begin
        clk = 1'b0;
        rst = 1'b1;

        instruction_in = 32'd0;

        wb_reg_write_en_in = 1'b0;
        wb_rd_addr_in = 5'd0;
        wb_rd_data_in = 32'd0;

        @(posedge clk);
        #1; rst = 1'b0;

        @(negedge clk);

        wb_reg_write_en_in = 1'b1;
        wb_rd_addr_in = 5'd1;
        wb_rd_data_in = 32'd10;

        @(posedge clk);
        #1;

        @(negedge clk);

        wb_rd_addr_in = 5'd2;
        wb_rd_data_in = 32'd20;

        @(posedge clk);
        #1;

        wb_reg_write_en_in = 1'b0;

        @(negedge clk);

        instruction_in = 32'h002082B3;

        #1;

        if (
            opcode_out == 7'b0110011 &&
            rd_out == 5'd5 &&
            rs1_out == 5'd1 &&
            rs2_out == 5'd2 &&
            rs1_data_out == 32'd10 &&
            rs2_data_out == 32'd20 &&
            reg_write_en_out == 1'b1 &&
            alu_src_out == 1'b0 &&
            alu_op_out == 2'b10
        )
            $display("PASS: ADD DECODE STAGE");
        else
            $display("FAIL: ADD DECODE STAGE");

        instruction_in = 32'h00A08293;

        #10;

        if (
            opcode_out == 7'b0010011 &&
            immediate_out == 32'd10 &&
            rs1_data_out == 32'd10 &&
            reg_write_en_out == 1'b1 &&
            alu_src_out == 1'b1 &&
            alu_op_out == 2'b00
        )
            $display("PASS: ADDI DECODE STAGE");
        else
            $display("FAIL: ADDI DECODE STAGE");

        instruction_in = 32'h00C0A283;

        #10;

        if (
            opcode_out == 7'b0000011 &&
            immediate_out == 32'd12 &&
            reg_write_en_out == 1'b1 &&
            alu_src_out == 1'b1 &&
            mem_read_en_out == 1'b1 &&
            mem_write_en_out == 1'b0 &&
            mem_to_reg_out == 1'b1
        )
            $display("PASS: LW DECODE STAGE");
        else
            $display("FAIL: LW DECODE STAGE");

        instruction_in = 32'h0020A623;

        #10;
        if (
            opcode_out == 7'b0100011 &&
            immediate_out == 32'd12 &&
            rs1_data_out == 32'd10 &&
            rs2_data_out == 32'd20 &&
            reg_write_en_out == 1'b0 &&
            alu_src_out == 1'b1 &&
            mem_read_en_out == 1'b0 &&
            mem_write_en_out == 1'b1 &&
            mem_to_reg_out == 1'b0
        )
            $display("PASS: SW DECODE STAGE");
        else
            $display("FAIL: SW DECODE STAGE");

        instruction_in = 32'h00000073;

        #10;

        if (
            reg_write_en_out == 1'b0 &&
            alu_src_out == 1'b0 &&
            mem_read_en_out == 1'b0 &&
            mem_write_en_out == 1'b0 &&
            mem_to_reg_out == 1'b0
        )
            $display("PASS: UNSUPPORTED INSTRUCTION");
        else
            $display("FAIL: UNSUPPORTED INSTRUCTION");

        $display("DECODE STAGE TESTING COMPLETE");
        $finish;
    end
endmodule