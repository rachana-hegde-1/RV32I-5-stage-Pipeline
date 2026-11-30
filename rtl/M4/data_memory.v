// data_memory.v  -- M4, Memory stage
// 64-word array 'mem'. addr_in[7:2] selects the word (word-aligned LW/SW only).
// Synchronous write on rising clk, combinational read (0 when mem_read_en_in = 0).
// No reset (spec Section 9 #6/#7).
module data_memory #(parameter ADDR_BITS = 6) (
    input         clk,
    input  [31:0] addr_in, write_data_in,
    input         mem_read_en_in, mem_write_en_in,
    output [31:0] read_data_out);

    reg [31:0] mem [0:(1<<ADDR_BITS)-1];

    wire [ADDR_BITS-1:0] word_addr = addr_in[ADDR_BITS+1:2];

    always @(posedge clk) begin
        if (mem_write_en_in)
            mem[word_addr] <= write_data_in;
    end

    assign read_data_out = mem_read_en_in ? mem[word_addr] : 32'b0;
endmodule
