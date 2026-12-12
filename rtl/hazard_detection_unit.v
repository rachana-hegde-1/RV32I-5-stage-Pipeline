
module hazard_detection_unit (
    input [31:0] ifid_instruction_in,
    input [4:0]  idex_rd_in,
    input        idex_mem_read_en_in,

    output reg   stall_out
);

    // Extract source register addresses and opcode
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [6:0] opcode;

    assign rs1   = ifid_instruction_in[19:15];
    assign rs2   = ifid_instruction_in[24:20];
    assign opcode = ifid_instruction_in[6:0];

    // Determine which source registers the instruction uses
    reg uses_rs1;
    reg uses_rs2;

    always @(*) begin

        uses_rs1 = 1'b0;
        uses_rs2 = 1'b0;

        case (opcode)

            // R-type: ADD, SUB, AND, OR, XOR
            7'b0110011: begin
                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;
            end

            // I-type: ADDI
            // Load: LW
            7'b0010011,
            7'b0000011: begin
                uses_rs1 = 1'b1;
            end

            // Store: SW
            7'b0100011: begin
                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;
            end

            default: begin
                uses_rs1 = 1'b0;
                uses_rs2 = 1'b0;
            end

        endcase
    end

    // Detect load-use hazard
    always @(*) begin

        stall_out = 1'b0;

        if (idex_mem_read_en_in &&
            (idex_rd_in != 5'd0) &&
            ((uses_rs1 && (idex_rd_in == rs1)) ||
             (uses_rs2 && (idex_rd_in == rs2)))) begin

            stall_out = 1'b1;

        end

    end

endmodule
