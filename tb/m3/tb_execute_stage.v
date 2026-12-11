// ============================================================================
// Execute-stage integration testbench (mentor's integration steps 4-6)
//   ID/EX -> ALU Input Select -> ALU -> EX/MEM
// Instance and wire names follow Interface Spec v1.1 Section 11, so the same
// connections drop straight into riscv_top.
//
// The testbench plays the part of the Decode stage: each cycle it presents the
// values that the Register File / Immediate Generator / Control Unit would
// produce for one of the 8 supported instructions (Control table, Section 5.3).
// A new instruction is applied EVERY cycle (back to back), so the pipelining
// is exercised too: instruction k enters ID/EX at edge k and leaves EX/MEM at
// edge k+1.
// ============================================================================
`timescale 1ns/1ps
module tb_execute_stage;
    reg clk, rst;

    // ---- "Decode stage" drivers (inputs of ID/EX) ----
    reg  [31:0] rs1_data_out, rs2_data_out, immediate_out;
    reg  [4:0]  rd_out;
    reg  [3:0]  ctl_alu_control_out;
    reg         ctl_alu_src_sel_out, ctl_mem_read_en_out, ctl_mem_write_en_out,
                ctl_reg_write_en_out, ctl_mem_to_reg_sel_out;

    // ---- ID/EX outputs ----
    wire [31:0] idex_rs1_data_out, idex_rs2_data_out, idex_immediate_out;
    wire [4:0]  idex_rd_out;
    wire [3:0]  idex_alu_control_out;
    wire        idex_alu_src_sel_out, idex_mem_read_en_out, idex_mem_write_en_out,
                idex_reg_write_en_out, idex_mem_to_reg_sel_out;
    // ---- Execute ----
    wire [31:0] alu_operand_b_out, alu_result_out;
    wire        zero_out;
    // ---- EX/MEM outputs ----
    wire [31:0] exmem_alu_result_out, exmem_store_data_out;
    wire [4:0]  exmem_rd_out;
    wire        exmem_mem_read_en_out, exmem_mem_write_en_out,
                exmem_reg_write_en_out, exmem_mem_to_reg_sel_out;

    id_ex_register u_id_ex (.clk(clk), .rst(rst),
        .rs1_data_in(rs1_data_out), .rs2_data_in(rs2_data_out), .immediate_in(immediate_out),
        .rd_in(rd_out), .alu_control_in(ctl_alu_control_out),
        .alu_src_sel_in(ctl_alu_src_sel_out),
        .mem_read_en_in(ctl_mem_read_en_out), .mem_write_en_in(ctl_mem_write_en_out),
        .reg_write_en_in(ctl_reg_write_en_out), .mem_to_reg_sel_in(ctl_mem_to_reg_sel_out),
        .rs1_data_out(idex_rs1_data_out), .rs2_data_out(idex_rs2_data_out),
        .immediate_out(idex_immediate_out), .rd_out(idex_rd_out),
        .alu_control_out(idex_alu_control_out), .alu_src_sel_out(idex_alu_src_sel_out),
        .mem_read_en_out(idex_mem_read_en_out), .mem_write_en_out(idex_mem_write_en_out),
        .reg_write_en_out(idex_reg_write_en_out), .mem_to_reg_sel_out(idex_mem_to_reg_sel_out));

    alu_input_select u_alu_src (.rs2_data_in(idex_rs2_data_out),
        .immediate_in(idex_immediate_out), .alu_src_sel_in(idex_alu_src_sel_out),
        .alu_operand_b_out(alu_operand_b_out));

    alu u_alu (.operand_a_in(idex_rs1_data_out), .operand_b_in(alu_operand_b_out),
        .alu_control_in(idex_alu_control_out),
        .alu_result_out(alu_result_out), .zero_out(zero_out));

    ex_mem_register u_ex_mem (.clk(clk), .rst(rst),
        .alu_result_in(alu_result_out), .store_data_in(idex_rs2_data_out),
        .rd_in(idex_rd_out),
        .mem_read_en_in(idex_mem_read_en_out), .mem_write_en_in(idex_mem_write_en_out),
        .reg_write_en_in(idex_reg_write_en_out), .mem_to_reg_sel_in(idex_mem_to_reg_sel_out),
        .alu_result_out(exmem_alu_result_out), .store_data_out(exmem_store_data_out),
        .rd_out(exmem_rd_out),
        .mem_read_en_out(exmem_mem_read_en_out), .mem_write_en_out(exmem_mem_write_en_out),
        .reg_write_en_out(exmem_reg_write_en_out), .mem_to_reg_sel_out(exmem_mem_to_reg_sel_out));

    initial clk = 0;
    always #5 clk = ~clk;

    // ---------------- instruction kinds ----------------
    localparam K_ADD = 0, K_SUB = 1, K_AND = 2, K_OR = 3, K_XOR = 4,
               K_ADDI = 5, K_LW = 6, K_SW = 7, K_NOP = 8;

    // expected EX/MEM contents for the instruction applied in the previous cycle
    reg [31:0] e_alu, e_st;
    reg [4:0]  e_rd;
    reg        e_mr, e_mw, e_rw, e_m2r;
    reg        e_valid;
    integer    errors, checks, n;
    reg [255:0] e_name;

    // Drive one instruction into the ID/EX inputs (what Decode would produce)
    // and compute what must come out of EX/MEM one edge later.
    task issue;
        input integer kind;
        input [31:0]  a, b, imm;     // rs1 value, rs2 value, immediate
        input [4:0]   rd;
        begin
            rs1_data_out = a; rs2_data_out = b; immediate_out = imm; rd_out = rd;
            case (kind)
              K_ADD : begin ctl_alu_control_out=4'b0000; ctl_alu_src_sel_out=0; ctl_mem_to_reg_sel_out=0;
                            ctl_reg_write_en_out=1; ctl_mem_read_en_out=0; ctl_mem_write_en_out=0;
                            e_alu = a + b; e_name = "ADD"; end
              K_SUB : begin ctl_alu_control_out=4'b0001; ctl_alu_src_sel_out=0; ctl_mem_to_reg_sel_out=0;
                            ctl_reg_write_en_out=1; ctl_mem_read_en_out=0; ctl_mem_write_en_out=0;
                            e_alu = a - b; e_name = "SUB"; end
              K_AND : begin ctl_alu_control_out=4'b0010; ctl_alu_src_sel_out=0; ctl_mem_to_reg_sel_out=0;
                            ctl_reg_write_en_out=1; ctl_mem_read_en_out=0; ctl_mem_write_en_out=0;
                            e_alu = a & b; e_name = "AND"; end
              K_OR  : begin ctl_alu_control_out=4'b0011; ctl_alu_src_sel_out=0; ctl_mem_to_reg_sel_out=0;
                            ctl_reg_write_en_out=1; ctl_mem_read_en_out=0; ctl_mem_write_en_out=0;
                            e_alu = a | b; e_name = "OR"; end
              K_XOR : begin ctl_alu_control_out=4'b0100; ctl_alu_src_sel_out=0; ctl_mem_to_reg_sel_out=0;
                            ctl_reg_write_en_out=1; ctl_mem_read_en_out=0; ctl_mem_write_en_out=0;
                            e_alu = a ^ b; e_name = "XOR"; end
              K_ADDI: begin ctl_alu_control_out=4'b0000; ctl_alu_src_sel_out=1; ctl_mem_to_reg_sel_out=0;
                            ctl_reg_write_en_out=1; ctl_mem_read_en_out=0; ctl_mem_write_en_out=0;
                            e_alu = a + imm; e_name = "ADDI"; end
              K_LW  : begin ctl_alu_control_out=4'b0000; ctl_alu_src_sel_out=1; ctl_mem_to_reg_sel_out=1;
                            ctl_reg_write_en_out=1; ctl_mem_read_en_out=1; ctl_mem_write_en_out=0;
                            e_alu = a + imm; e_name = "LW"; end
              K_SW  : begin ctl_alu_control_out=4'b0000; ctl_alu_src_sel_out=1; ctl_mem_to_reg_sel_out=0;
                            ctl_reg_write_en_out=0; ctl_mem_read_en_out=0; ctl_mem_write_en_out=1;
                            e_alu = a + imm; e_name = "SW"; end
              default: begin  // NOP / unsupported: everything off (Section 5.3)
                            ctl_alu_control_out=4'b0000; ctl_alu_src_sel_out=0; ctl_mem_to_reg_sel_out=0;
                            ctl_reg_write_en_out=0; ctl_mem_read_en_out=0; ctl_mem_write_en_out=0;
                            e_alu = a + b; e_name = "NOP"; end
            endcase
            e_st  = b;                         // store data is ALWAYS rs2, never the immediate
            e_rd  = rd;
            e_mr  = ctl_mem_read_en_out; e_mw = ctl_mem_write_en_out;
            e_rw  = ctl_reg_write_en_out; e_m2r = ctl_mem_to_reg_sel_out;
        end
    endtask

    // One clock: apply an instruction, wait for the edge, then check the
    // PREVIOUS instruction at the EX/MEM output (one stage behind).
    reg [31:0] p_alu, p_st; reg [4:0] p_rd; reg p_mr, p_mw, p_rw, p_m2r; reg p_valid;
    reg [255:0] p_name;
    // Two-deep tracking: what is in ID/EX now (c1) and what must be in EX/MEM (c2)
    reg [31:0] c1_alu, c1_st; reg [4:0] c1_rd; reg c1_mr, c1_mw, c1_rw, c1_m2r, c1_v; reg [255:0] c1_name;
    reg [31:0] c2_alu, c2_st; reg [4:0] c2_rd; reg c2_mr, c2_mw, c2_rw, c2_m2r, c2_v; reg [255:0] c2_name;

    task step;   // advance exactly one clock edge and verify both pipeline registers
        begin
            @(posedge clk);
            // shift scoreboard: instruction presented before this edge is now in ID/EX
            c2_alu = c1_alu; c2_st = c1_st; c2_rd = c1_rd; c2_mr = c1_mr; c2_mw = c1_mw;
            c2_rw = c1_rw; c2_m2r = c1_m2r; c2_v = c1_v; c2_name = c1_name;
            c1_alu = e_alu; c1_st = e_st; c1_rd = e_rd; c1_mr = e_mr; c1_mw = e_mw;
            c1_rw = e_rw; c1_m2r = e_m2r; c1_v = e_valid; c1_name = e_name;
            #1;
            // ID/EX must hold the instruction just presented
            if (c1_v) begin
                checks = checks + 1;
                if (idex_rd_out !== c1_rd || idex_mem_read_en_out !== c1_mr ||
                    idex_mem_write_en_out !== c1_mw || idex_reg_write_en_out !== c1_rw ||
                    idex_mem_to_reg_sel_out !== c1_m2r || idex_rs2_data_out !== c1_st ||
                    idex_alu_control_out !== ctl_alu_control_out || idex_alu_src_sel_out !== ctl_alu_src_sel_out) begin
                    errors = errors + 1;
                    $display("FAIL ID/EX content (%0s) @%0t", c1_name, $time);
                end
            end
            // EX/MEM must hold the instruction that was in ID/EX one edge ago
            if (c2_v) begin
                checks = checks + 1;
                if (exmem_alu_result_out !== c2_alu || exmem_store_data_out !== c2_st ||
                    exmem_rd_out !== c2_rd || exmem_mem_read_en_out !== c2_mr ||
                    exmem_mem_write_en_out !== c2_mw || exmem_reg_write_en_out !== c2_rw ||
                    exmem_mem_to_reg_sel_out !== c2_m2r) begin
                    errors = errors + 1;
                    $display("FAIL EX/MEM (%0s) @%0t: alu=%h st=%h rd=%0d mr=%b mw=%b rw=%b m2r=%b",
                        c2_name, $time, exmem_alu_result_out, exmem_store_data_out, exmem_rd_out,
                        exmem_mem_read_en_out, exmem_mem_write_en_out, exmem_reg_write_en_out,
                        exmem_mem_to_reg_sel_out);
                    $display("     expected       alu=%h st=%h rd=%0d mr=%b mw=%b rw=%b m2r=%b",
                        c2_alu, c2_st, c2_rd, c2_mr, c2_mw, c2_rw, c2_m2r);
                end
            end
        end
    endtask

    integer k;
    reg [31:0] ra, rb, rimm; reg [4:0] rrd;

    initial begin
        $dumpfile("sim/m3/tb_execute_stage.vcd"); $dumpvars(0, tb_execute_stage);
        errors = 0; checks = 0;
        c1_v = 0; c2_v = 0; e_valid = 0;
        rs1_data_out = 0; rs2_data_out = 0; immediate_out = 0; rd_out = 0;
        ctl_alu_control_out = 0; ctl_alu_src_sel_out = 0; ctl_mem_read_en_out = 0;
        ctl_mem_write_en_out = 0; ctl_reg_write_en_out = 0; ctl_mem_to_reg_sel_out = 0;

        // ---- reset for 2 cycles (spec Section 11): registers must hold zeros ----
        rst = 1;
        @(posedge clk); @(posedge clk); #1;
        if ({exmem_alu_result_out, exmem_store_data_out, exmem_rd_out, exmem_mem_read_en_out,
             exmem_mem_write_en_out, exmem_reg_write_en_out, exmem_mem_to_reg_sel_out} !== 0) begin
            errors = errors + 1; $display("FAIL: EX/MEM not cleared by reset");
        end
        if (idex_reg_write_en_out !== 0 || idex_mem_write_en_out !== 0) begin
            errors = errors + 1; $display("FAIL: ID/EX not cleared by reset");
        end
        rst = 0; e_valid = 0;

        // ---- Directed: the mentor's 8 instructions, back to back ----
        // (values chosen like the reference program: x1=5, x2=3)
        e_valid = 1;
        issue(K_ADD,  32'd5,  32'd3,  32'hDEAD0000, 5'd3); step;   // x3 = 8
        issue(K_SUB,  32'd5,  32'd3,  32'hDEAD0000, 5'd4); step;   // x4 = 2
        issue(K_AND,  32'd5,  32'd3,  32'hDEAD0000, 5'd5); step;   // x5 = 1
        issue(K_OR,   32'd5,  32'd3,  32'hDEAD0000, 5'd6); step;   // x6 = 7
        issue(K_XOR,  32'd5,  32'd3,  32'hDEAD0000, 5'd7); step;   // x7 = 6
        issue(K_ADDI, 32'd5,  32'hBAD0BAD0, 32'hFFFFFFFE, 5'd1); step;  // x1 = 5 + (-2) = 3, rs2 ignored
        issue(K_LW,   32'h10, 32'hBAD0BAD0, 32'd8,  5'd8); step;   // addr = 0x18
        issue(K_SW,   32'h20, 32'h0000CAFE, 32'd4,  5'd0); step;   // addr = 0x24, store_data = rs2
        issue(K_NOP,  32'd0,  32'd0,  32'd0, 5'd0); step;
        issue(K_NOP,  32'd0,  32'd0,  32'd0, 5'd0); step;          // flush last results through

        // explicit value spot-checks of the reference results
        issue(K_ADD,  32'd5,  32'd3, 0, 5'd3); step; step;
        if (exmem_alu_result_out !== 32'd8) begin errors = errors + 1; $display("FAIL: ADD 5+3 != 8"); end

        // ---- negative / wrap-around values ----
        issue(K_SUB,  32'd3,  32'd5,  0, 5'd9); step;              // -2
        issue(K_ADD,  32'hFFFFFFFF, 32'd1, 0, 5'd10); step;        // wraps to 0
        issue(K_LW,   32'd0,  32'd0, 32'hFFFFFFFC, 5'd11); step;   // negative offset -> 0xFFFFFFFC
        step; step;

        // ---- reset in the middle of a stream: in-flight instructions are dropped ----
        issue(K_SW, 32'd0, 32'h12345678, 32'd0, 5'd0); step;
        rst = 1; c1_v = 0; c2_v = 0; e_valid = 0;
        @(posedge clk); @(posedge clk); #1;
        if (exmem_mem_write_en_out !== 0 || idex_mem_write_en_out !== 0 || exmem_reg_write_en_out !== 0) begin
            errors = errors + 1; $display("FAIL: reset did not kill in-flight SW");
        end
        rst = 0; e_valid = 1;

        // ---- 3000 random instructions streamed back to back ----
        for (n = 0; n < 3000; n = n + 1) begin
            ra = $random; rb = $random; rimm = $random; rrd = $random;
            k = {$random} % 9;
            issue(k, ra, rb, rimm, rrd);
            step;
        end
        issue(K_NOP, 0, 0, 0, 0); step; step;

        $display("tb_execute_stage: %0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("tb_execute_stage: PASS"); else $display("tb_execute_stage: FAIL");
        $finish;
    end
endmodule
