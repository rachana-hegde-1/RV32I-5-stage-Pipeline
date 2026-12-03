module control_unit (
    input wire [6:0] opcode_in,
    output reg reg_write_en_out,
    output reg alu_src_out,
    output reg [1:0] alu_op_out,
    output reg mem_read_en_out,
    output reg mem_write_en_out,
    output reg mem_to_reg_out
);

    // CONTROL SIGNAL GENERATION
    always @(*) begin
        // Default control signal values
        reg_write_en_out = 1'b0;

        alu_src_out = 1'b0;
        alu_op_out = 2'b00;

        mem_read_en_out = 1'b0;
        mem_write_en_out = 1'b0;

        mem_to_reg_out = 1'b0;

        case (opcode_in)

            // R-TYPE INSTRUCTIONS
            // ADD, SUB, AND, OR, XOR
            7'b0110011:
            begin
                reg_write_en_out = 1'b1;

                alu_src_out = 1'b0;
                alu_op_out = 2'b10;

                mem_read_en_out = 1'b0;
                mem_write_en_out = 1'b0;

                mem_to_reg_out = 1'b0;

            end

            // I-TYPE INSTRUCTION
            // ADDI
            7'b0010011:
            begin
                reg_write_en_out = 1'b1;

                alu_src_out = 1'b1;
                alu_op_out = 2'b00;

                mem_read_en_out = 1'b0;
                mem_write_en_out = 1'b0;

                mem_to_reg_out = 1'b0;

            end 

            // LOAD INSTRUCTION
            // LW
            7'b0000011:
            begin
                reg_write_en_out = 1'b1;

                alu_src_out = 1'b1;
                alu_op_out = 2'b00;

                mem_read_en_out = 1'b1;
                mem_write_en_out = 1'b0;

                mem_to_reg_out = 1'b1;
            end

            // STORE INSTRUCTION
            // SW

            7'b0100011:
            begin
                reg_write_en_out = 1'b0;

                alu_src_out = 1'b1;
                alu_op_out = 2'b00;

                mem_read_en_out = 1'b0;
                mem_write_en_out = 1'b1;

                mem_to_reg_out = 1'b0;

            end

            // UNSUPPORTED INSTRUCTIONS
            default:
            begin

                reg_write_en_out = 1'b0;

                alu_src_out = 1'b0;
                alu_op_out = 2'b00;

                mem_read_en_out = 1'b0;
                mem_write_en_out = 1'b0;

                mem_to_reg_out = 1'b0;

            end
        endcase
    end

    // FUTURE IMPLEMENTATION: BRANCH INSTRUCTIONS
    // BEQ, BNE, BLT, BGE
    // Future control outputs to be added:
    // reg branch_en_out;
    // reg [1:0] branch_type_out;
    // Example branch opcode detection:
    // wire is_branch;
    // assign is_branch = (opcode_in == 7'b1100011);
    // These signals can be used by branch
    // comparison and next-PC selection logic.

    // FUTURE IMPLEMENTATION: JUMP INSTRUCTIONS
    // JAL, JALR
    // Future control outputs to be added:
    // reg jump_en_out;
    // reg jalr_en_out;
    // Example jump opcode detection:
    // wire is_jal;
    // wire is_jalr;
    // assign is_jal = (opcode_in == 7'b1101111);
    // assign is_jalr = (opcode_in == 7'b1100111);
    // These signals can control the next-PC
    // selection and return-address write-back logic.
endmodule
