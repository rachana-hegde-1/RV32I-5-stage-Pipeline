module forwarding_unit (
    input  wire [4:0] idex_rs1,
    input  wire [4:0] idex_rs2,

    input  wire [4:0] exmem_rd,
    input  wire       exmem_reg_write,
    input  wire       exmem_mem_read,

    input  wire [4:0] memwb_rd,
    input  wire       memwb_reg_write,

    output reg  [1:0] forward_a,
    output reg  [1:0] forward_b
);

    always @(*) begin
        // Default: use ID/EX register values
        forward_a = 2'b00;
        forward_b = 2'b00;

        // Forwarding for RS1
        // EX/MEM has priority, but EX/MEM loads are excluded.
        if (exmem_reg_write &&
            !exmem_mem_read &&
            (exmem_rd != 5'd0) &&
            (exmem_rd == idex_rs1))
            forward_a = 2'b10;

        else if (memwb_reg_write &&
                 (memwb_rd != 5'd0) &&
                 (memwb_rd == idex_rs1))
            forward_a = 2'b01;

        // Forwarding for RS2
        if (exmem_reg_write &&
            !exmem_mem_read &&
            (exmem_rd != 5'd0) &&
            (exmem_rd == idex_rs2))
            forward_b = 2'b10;

        else if (memwb_reg_write &&
                 (memwb_rd != 5'd0) &&
                 (memwb_rd == idex_rs2))
            forward_b = 2'b01;
    end

endmodule