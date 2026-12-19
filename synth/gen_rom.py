import sys
words = [l.strip() for l in open(sys.argv[1]) if l.strip()]
lines = ["module instruction_memory #(parameter ADDR_BITS = 6, parameter INIT_FILE = \"program.hex\") (",
         "    input [31:0] pc_in, output reg [31:0] instruction_out);",
         "    always @* begin", "        case (pc_in[ADDR_BITS+1:2])"]
for i, w in enumerate(words):
    lines.append("            6'd%d: instruction_out = 32'h%s;" % (i, w.upper()))
lines += ["            default: instruction_out = 32'h00000013;", "        endcase", "    end", "endmodule"]
open(sys.argv[2], "w").write("\n".join(lines) + "\n")
