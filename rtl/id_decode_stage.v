
module instruction_decoder (
    input wire [31:0] instruction_in,
    output wire [6:0] opcode_out,
    output wire [4:0] rd_out,
    output wire [2:0] funct3_out,
    output wire [4:0] rs1_out,
    output wire [4:0] rs2_out,
    output wire [6:0] funct7_out
);
    assign opcode_out = instruction_in[6:0];// Extract opcode

    assign rd_out = instruction_in[11:7];// Extract destination register

    assign funct3_out = instruction_in[14:12];// Extract function fields
    assign funct7_out = instruction_in[31:25];// Extract function fields

    assign rs1_out = instruction_in[19:15]; // Extract source registers
    assign rs2_out = instruction_in[24:20]; // Extract source registers

    // FUTURE IMPLEMENTATION: BRANCH INSTRUCTION

    // wire is_branch;
    // assign is_branch = (opcode_out == 7'b1100011);

    // B-type immediate extraction
    // wire [12:0] branch_immediate;
    // assign branch_immediate = {
    //     instruction_in[31],
    //     instruction_in[7],
    //     instruction_in[30:25],
    //     instruction_in[11:8],
    //     1'b0
    // };

    // FUTURE IMPLEMENTATION: JUMP INSTRUCTIONS

    // wire is_jal;
    // assign is_jal = (opcode_out == 7'b1101111);

    // wire is_jalr;
    // assign is_jalr = (opcode_out == 7'b1100111);

    // J-type immediate extraction
    // wire [20:0] jump_immediate;
    // assign jump_immediate = {
    //     instruction_in[31],
    //     instruction_in[19:12],
    //     instruction_in[20],
    //     instruction_in[30:21],
    //     1'b0
    // };

    // FUTURE IMPLEMENTATION: CSR INSTRUCTIONS

    // wire is_csr;
    // assign is_csr = (opcode_out == 7'b1110011);

endmodule
