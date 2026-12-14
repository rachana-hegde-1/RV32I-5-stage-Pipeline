module forwarding_mux (
    input  wire [31:0] idex_data_in,
    input  wire [31:0] exmem_data_in,
    input  wire [31:0] memwb_data_in,
    input  wire [1:0]  forward_sel_in,

    output reg  [31:0] forward_data_out
);

    always @(*) begin
        case (forward_sel_in)
            2'b00: forward_data_out = idex_data_in;
            2'b01: forward_data_out = memwb_data_in;
            2'b10: forward_data_out = exmem_data_in;
            default: forward_data_out = idex_data_in;
        endcase
    end

endmodule