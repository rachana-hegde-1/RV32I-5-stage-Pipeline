module immediate_generator (
    input wire [31:0] instruction_in,
    input wire [6:0] opcode_in,
    output reg [31:0] immediate_out
);
    always @(*) begin  // IMMEDIATE GENERATION

        // Default immediate value
        immediate_out = 32'd0;

        case (opcode_in)

            // I-TYPE INSTRUCTIONS
            // ADDI, LW
            7'b0010011,     // ADDI
            7'b0000011:     // LW
            begin
                // Extract 12-bit immediate
                // Sign-extend to 32 bits
                immediate_out = {
                    {20{instruction_in[31]}},
                    instruction_in[31:20]
                };
            end

            // S-TYPE INSTRUCTION
            // SW
              7'b0100011:
            begin
                // Extract 12-bit immediate
                // Immediate is split across two fields
                immediate_out = {
                    {20{instruction_in[31]}},
                    instruction_in[31:25],
                    instruction_in[11:7]
                };
            end

            // UNSUPPORTED INSTRUCTIONS
            default:
            begin
                immediate_out = 32'd0;
            end
        endcase
    end

    // FUTURE IMPLEMENTATION: B-TYPE IMMEDIATE
    // BEQ, BNE, BLT, BGE

    // wire [12:0] branch_immediate;
    // assign branch_immediate = {
    //     instruction_in[31],
    //     instruction_in[7],
    //     instruction_in[30:25],
    //     instruction_in[11:8],
    //     1'b0
    // };
    // wire [31:0] branch_immediate_extended;
    // assign branch_immediate_extended = {
    //     {19{branch_immediate[12]}},
    //     branch_immediate
    // };

    // FUTURE IMPLEMENTATION: U-TYPE IMMEDIATE
    // LUI, AUIPC
    // wire [31:0] upper_immediate;
    // assign upper_immediate = {
    //     instruction_in[31:12],
    //     12'b0
    // };

    // FUTURE IMPLEMENTATION: J-TYPE IMMEDIATE
    // JAL
    // wire [20:0] jump_immediate;
    // assign jump_immediate = {
    //     instruction_in[31],
    //     instruction_in[19:12],
    //     instruction_in[20],
    //     instruction_in[30:21],
    //     1'b0
    // };
    // wire [31:0] jump_immediate_extended;
    // assign jump_immediate_extended = {
    //     {11{jump_immediate[20]}},
    //     jump_immediate
    // };
endmodule
