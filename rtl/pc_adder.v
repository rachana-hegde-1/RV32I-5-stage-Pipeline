module pc_adder (
    input  wire [31:0] pc_in,
    output wire [31:0] next_pc_out
);

    assign next_pc_out = pc_in + 32'd4;

endmodule
