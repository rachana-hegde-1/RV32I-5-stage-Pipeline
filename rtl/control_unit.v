module control_unit (
    input wire [6:0] opcode_in,    // Instruction fields
    input wire [2:0] funct3_in,    // Instruction fields
    input wire [6:0] funct7_in,    // Instruction fields

    // ALU control
    output reg [3:0] alu_control_out,

    // Operand selection
    output reg alu_src_sel_out,

    // Memory control
    output reg mem_read_en_out,
    output reg mem_write_en_out,

    // Register write control
    output reg reg_write_en_out,

    // Write-back selection
    output reg mem_to_reg_sel_out

);

    // CONTROL SIGNAL GENERATION

    always @(*) begin

        // Default control signal values
        alu_control_out = 4'b0000;

        alu_src_sel_out = 1'b0;

        mem_read_en_out = 1'b0;
        mem_write_en_out = 1'b0;

        reg_write_en_out = 1'b0;

        mem_to_reg_sel_out = 1'b0;


        case (opcode_in)
            // R-TYPE INSTRUCTIONS
            // ADD, SUB, AND, OR, XOR
            7'b0110011:
            begin

                case ({funct3_in, funct7_in})

                    // ADD
                    {3'b000, 7'b0000000}:
                    begin
                        alu_control_out = 4'b0000;
                        reg_write_en_out = 1'b1;
                    end

                    // SUB
                    {3'b000, 7'b0100000}:
                    begin
                        alu_control_out = 4'b0001;
                        reg_write_en_out = 1'b1;
                    end

                    // AND
                    {3'b111, 7'b0000000}:
                    begin
                        alu_control_out = 4'b0010;
                        reg_write_en_out = 1'b1;
                    end

                    // OR
                    {3'b110, 7'b0000000}:
                    begin
                        alu_control_out = 4'b0011;
                        reg_write_en_out = 1'b1;
                    end

                    // XOR
                    {3'b100, 7'b0000000}:
                    begin
                        alu_control_out = 4'b0100;
                        reg_write_en_out = 1'b1;
                    end

                    // Unsupported R-type operation
                    default:
                    begin
                        // Keep all control signals at zero
                    end

                endcase

            end

            // I-TYPE INSTRUCTION
            // ADDI

            7'b0010011:
            begin

                if (funct3_in == 3'b000) begin

                    alu_control_out = 4'b0000;
                    alu_src_sel_out = 1'b1;
                    reg_write_en_out = 1'b1;

                end

            end

            // LOAD INSTRUCTION
            // LW

            7'b0000011:
            begin

                if (funct3_in == 3'b010) begin

                    alu_control_out = 4'b0000;
                    alu_src_sel_out = 1'b1;

                    mem_read_en_out = 1'b1;
                    reg_write_en_out = 1'b1;

                    mem_to_reg_sel_out = 1'b1;

                end

            end

            // STORE INSTRUCTION
            // SW

            7'b0100011:
            begin

                if (funct3_in == 3'b010) begin

                    alu_control_out = 4'b0000;
                    alu_src_sel_out = 1'b1;

                    mem_write_en_out = 1'b1;

                end

            end


            // UNSUPPORTED INSTRUCTIONS

            default:
            begin
                // Keep all control signals at zero
            end

        endcase

    end


    // FUTURE IMPLEMENTATION: BRANCH INSTRUCTIONS
    // BEQ, BNE, BLT, BGE

    // Future control outputs can be added:
    //
    // reg branch_en_out;
    // reg [1:0] branch_type_out;
    //
    // Example branch opcode detection:
    //
    // wire is_branch;
    // assign is_branch = (opcode_in == 7'b1100011);
    //
    // Branch comparison and next-PC selection
    // logic can use these signals.


    // FUTURE IMPLEMENTATION: JUMP INSTRUCTIONS
    // JAL, JALR

    // Future control outputs can be added:
    //
    // reg jump_en_out;
    // reg jalr_en_out;
    //
    // Example jump opcode detection:
    //
    // wire is_jal;
    // wire is_jalr;
    //
    // assign is_jal = (opcode_in == 7'b1101111);
    // assign is_jalr = (opcode_in == 7'b1100111);
    //
    // These signals can control next-PC selection
    // and return-address write-back logic.


endmodule