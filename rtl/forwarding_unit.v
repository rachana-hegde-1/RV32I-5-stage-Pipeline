
module forwarding_unit (
    input  wire [4:0] idex_rs1,
    input  wire [4:0] idex_rs2,

    input  wire [4:0] exmem_rd,
    input  wire       exmem_reg_write,

    input  wire [4:0] memwb_rd,
    input  wire       memwb_reg_write,

    output reg  [1:0] forward_a,
    output reg  [1:0] forward_b
);

    always @(*) begin
        // Default: use values stored in ID/EX.
        forward_a = 2'b00;
        forward_b = 2'b00;

<<<<<<< HEAD
        // EX/MEM forwarding has priority, but loads are excluded.
=======
        // Forwarding for RS1
        // EX/MEM has priority over MEM/WB.
>>>>>>> c7dc23c (Align forwarding unit with ISA specification)
        if (exmem_reg_write &&
            (exmem_rd != 5'd0) &&
            (exmem_rd == idex_rs1))
            forward_a = 2'b10;

        else if (memwb_reg_write &&
                 (memwb_rd != 5'd0) &&
                 (memwb_rd == idex_rs1))
            forward_a = 2'b01;

        if (exmem_reg_write &&
            (exmem_rd != 5'd0) &&
            (exmem_rd == idex_rs2))
            forward_b = 2'b10;

        else if (memwb_reg_write &&
                 (memwb_rd != 5'd0) &&
                 (memwb_rd == idex_rs2))
            forward_b = 2'b01;
    end

endmodule
