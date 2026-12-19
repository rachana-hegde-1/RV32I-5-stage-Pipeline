module instruction_memory #(parameter ADDR_BITS = 6, parameter INIT_FILE = "program.hex") (
    input [31:0] pc_in, output reg [31:0] instruction_out);
    always @* begin
        case (pc_in[ADDR_BITS+1:2])
            6'd0: instruction_out = 32'h00500093;
            6'd1: instruction_out = 32'h00300113;
            6'd2: instruction_out = 32'h00000013;
            6'd3: instruction_out = 32'h00000013;
            6'd4: instruction_out = 32'h00000013;
            6'd5: instruction_out = 32'h002081B3;
            6'd6: instruction_out = 32'h40208233;
            6'd7: instruction_out = 32'h0020F2B3;
            6'd8: instruction_out = 32'h0020E333;
            6'd9: instruction_out = 32'h0020C3B3;
            6'd10: instruction_out = 32'h00302023;
            6'd11: instruction_out = 32'h00002403;
            6'd12: instruction_out = 32'h00000013;
            6'd13: instruction_out = 32'h00000013;
            6'd14: instruction_out = 32'h00000013;
            default: instruction_out = 32'h00000013;
        endcase
    end
endmodule
