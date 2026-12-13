module program_counter (
    input  wire        clk,
    input  wire        rst,
    input  wire        write_en_in,
    input  wire [31:0] next_pc_in,
    output reg  [31:0] pc_out
);

    always @(posedge clk) begin
        if (rst) begin
            pc_out <= 32'h00000000;
        end else if (write_en_in) begin
            pc_out <= next_pc_in;
        end
    end

endmodule
