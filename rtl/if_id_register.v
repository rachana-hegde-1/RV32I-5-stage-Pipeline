module if_id_register (
    input  wire        clk,
    input  wire        rst,
    input  wire        write_en_in,
    input  wire [31:0] pc_in,
    input  wire [31:0] instruction_in,
    output reg  [31:0] pc_out,
    output reg  [31:0] instruction_out
);

    always @(posedge clk) begin
        if (rst) begin
            pc_out          <= 32'h00000000;
            instruction_out <= 32'h00000000;
        end else if (write_en_in) begin
            pc_out          <= pc_in;
            instruction_out <= instruction_in;
        end
    end

endmodule
