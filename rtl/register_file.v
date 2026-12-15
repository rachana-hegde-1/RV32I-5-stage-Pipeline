module register_file (
    input wire clk,
    input wire rst,
    input wire [4:0] rs1_addr_in,// Read addresses
    input wire [4:0] rs2_addr_in,// Read addresses
    input wire [4:0] rd_addr_in,// Write address
    input wire [31:0] rd_data_in,// Write data
    input wire reg_write_en_in,    // Write enable signal
    output wire [31:0] rs1_data_out,    // Read data outputs
    output wire [31:0] rs2_data_out    // Read data outputs
);

    // REGISTER ARRAY
    // 32 registers 32 bits wide(each)

    reg [31:0] regs [0:31];
    integer i;

    // READ PORT 1
    // x0 always returns zero
    // Other registers return their stored values

    assign rs1_data_out =
        (rs1_addr_in == 5'd0) ? 32'd0 :
        (reg_write_en_in && (rd_addr_in == rs1_addr_in)) ? rd_data_in :
        regs[rs1_addr_in];

    // READ PORT 2

    assign rs2_data_out =
        (rs2_addr_in == 5'd0) ? 32'd0 :
        (reg_write_en_in && (rd_addr_in == rs2_addr_in)) ? rd_data_in :
        regs[rs2_addr_in];

    // SYNCHRONOUS WRITE AND RESET
    always @(posedge clk) begin

        if (rst) begin
            // Reset all 32 registers
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'd0;
        end

        else if (reg_write_en_in && (rd_addr_in != 5'd0)) begin
            // Write data into selected register
            regs[rd_addr_in] <= rd_data_in;
        end
    end

    // FUTURE IMPLEMENTATION

    // Additional register-file read ports can be introduced if a future processor architecture
    // requires more than two source operands.
    // Example: reg [31:0] rs3_data;
    // assign rs3_data = regs[rs3_addr_in];

    // Register-file banking or additional write
    // ports are also possible future enhancements.

endmodule