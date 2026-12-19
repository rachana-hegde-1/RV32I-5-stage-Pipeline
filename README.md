# RV32I 5-Stage Pipelined Processor (SIP 4.0)

A 32-bit, five-stage pipelined RISC-V processor implementing the specified RV32I instruction subset: ADD, SUB, ADDI, AND, OR, XOR, LW, and SW. The processor includes EX/MEM and MEM/WB data forwarding, load-use hazard detection, and pipeline stalling. Branch instructions are not implemented.

| Member | Stage | Modules |
|---|---|---|
| Rachana Hegde | Fetch | program_counter, pc_adder, instruction_memory, if_id_register |
| Deetya | Decode | instruction_decoder, register_file, immediate_generator, control_unit |
| Suravi | Execute | alu, alu_input_select, id_ex_register, ex_mem_register |
| Samia | Memory, Write-Back | data_memory, mem_wb_register, write_back_logic |
| Shared | | riscv_top, tb_riscv_top, synthesis, physical design |

Folders: rtl/ (design), tb/m1-m4 and sim/m1-m4 (per-member tests and results), tb/ and sim/ (top-level tests), program/ (program.hex, program_extra.hex), synth/ (Phase B scripts and reports).


Naming follows the team Interface Specification v1.2.

Run the full processor test from the repo root:

    iverilog -g2001 -o sim/top.vvp rtl/*.v tb/tb_riscv_top.v
    vvp sim/top.vvp

## Synthesis (SKY130HD)

The synthesis top module `riscv_top` exposes two debug outputs:

- `debug_pc_out[31:0]`: current processor program counter.
- `debug_writeback_data_out[31:0]`: register write-back data.

These outputs make internal processor activity observable during synthesis.

The synthesis flow uses:
- Yosys for synthesis.
- SKY130HD standard-cell library for technology mapping.
- `synth/instruction_memory_rom.v` as the synthesis-only instruction ROM fallback.
- `synth/gen_rom.py` to generate the ROM from `program/program.hex`.

The simulation RTL continues to use `rtl/instruction_memory.v`.

Run the standalone synthesis script from the repository root:

    yosys -s synth/synth.ys

The generated mapped netlist is `synth/riscv_top_sky130.v`.
