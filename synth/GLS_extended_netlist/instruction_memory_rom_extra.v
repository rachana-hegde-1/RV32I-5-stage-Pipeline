module instruction_memory #(parameter ADDR_BITS = 6, parameter INIT_FILE = "program.hex") (
    input [31:0] pc_in, output reg [31:0] instruction_out);
    always @* begin
        case (pc_in[ADDR_BITS+1:2])
            6'd0: instruction_out = 32'h06400093;
            6'd1: instruction_out = 32'hFF900113;
            6'd2: instruction_out = 32'h7FF00193;
            6'd3: instruction_out = 32'h80000213;
            6'd4: instruction_out = 32'h00000013;
            6'd5: instruction_out = 32'h00000013;
            6'd6: instruction_out = 32'h00000013;
            6'd7: instruction_out = 32'h0020A423;
            6'd8: instruction_out = 32'h0080A283;
            6'd9: instruction_out = 32'hFE30AE23;
            6'd10: instruction_out = 32'h0040A023;
            6'd11: instruction_out = 32'hFFC0A303;
            6'd12: instruction_out = 32'h0000A383;
            6'd13: instruction_out = 32'h00310433;
            6'd14: instruction_out = 32'h403104B3;
            6'd15: instruction_out = 32'h0041C533;
            6'd16: instruction_out = 32'h0041F5B3;
            6'd17: instruction_out = 32'h0041E633;
            6'd18: instruction_out = 32'h002096B3;
            6'd19: instruction_out = 32'h0F01F713;
            6'd20: instruction_out = 32'h123457B7;
            6'd21: instruction_out = 32'h00108863;
            6'd22: instruction_out = 32'h4020D833;
            6'd23: instruction_out = 32'h00500013;
            6'd24: instruction_out = 32'h00000013;
            6'd25: instruction_out = 32'h00000013;
            6'd26: instruction_out = 32'h00000013;
            6'd27: instruction_out = 32'h001008B3;
            default: instruction_out = 32'h00000013;
        endcase
    end
endmodule
