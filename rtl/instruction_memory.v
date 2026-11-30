module instruction_memory #(
    parameter ADDR_BITS = 6,
    parameter INIT_FILE = "program.hex"
) (
    input  wire [31:0] pc_in,
    output wire [31:0] instruction_out
);

    localparam DEPTH = 1 << ADDR_BITS;

    reg [31:0] mem [0:DEPTH-1];

    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            mem[i] = 32'h00000013;

        $readmemh(INIT_FILE, mem);
    end

    assign instruction_out = mem[pc_in[ADDR_BITS+1:2]];

endmodule
