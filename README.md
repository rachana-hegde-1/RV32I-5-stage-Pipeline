# RV32I 5-Stage Pipelined Processor (SIP 4.0)

A 32-bit, five-stage pipelined RISC-V processor implementing a specified subset of the RV32I instruction set.

## 1. Processor Overview

**Supported instructions:**
- Arithmetic: `ADD`, `SUB`, `ADDI`
- Logical: `AND`, `OR`, `XOR`
- Memory: `LW`, `SW`

The processor implements:
- Five pipeline stages: IF, ID, EX, MEM and WB.
- EX/MEM and MEM/WB data forwarding.
- Load-use hazard detection.
- Pipeline stalling.
- Register-file write-through.

**Branch instructions are not implemented.** This is an RV32I subset implementation, not a fully compliant RV32I processor.

## 2. Team Module Ownership

| Member | Stage | Modules |
|---|---|---|
| Rachana Hegde | Fetch | program_counter, pc_adder, instruction_memory, if_id_register |
| Deetya | Decode | instruction_decoder, register_file, immediate_generator, control_unit, forwarding_unit |
| Suravi | Execute | alu, alu_input_select, id_ex_register, ex_mem_register |
| Samia | Memory, Write-Back | data_memory, mem_wb_register, write_back_logic, hazard_detection_unit |
| Shared | Integration | riscv_top, testbenches, synthesis and physical design |

Naming follows Team Interface Specification v1.2.

## 3. Repository Structure

- `rtl/` — Processor RTL modules.
- `tb/` — Top-level and module-level testbenches.
- `tb/m1-m4/` — Member-specific testbenches.
- `sim/` — Simulation outputs, logs, traces and SKY130HD models.
- `sim/m1-m4/` — Member-specific simulation results.
- `sim/sky130/` — SKY130HD functional standard-cell models.
- `program/` — Instruction memory initialization files.
- `synth/` — Synthesis scripts, reports and mapped netlists.
- `synth/GLS_extended_netlist/` — Extended-program netlist and associated synthesis artifacts.

## 4. RTL Simulation

Run the baseline processor simulation from the repository root:

```bash
iverilog -g2001 -o sim/top.vvp rtl/*.v tb/tb_riscv_top.v
vvp sim/top.vvp
```

The simulation RTL uses `rtl/instruction_memory.v` and the program initialization files under `program/`.

## 5. Logic Synthesis — SKY130HD

### 5.1 Synthesis Environment

- Synthesis tool: Yosys
- Technology: SkyWater SKY130HD
- Standard-cell library: `sky130_fd_sc_hd__tt_025C_1v80.lib`
- Top module: `riscv_top`

The top-level processor exposes two debug outputs:

- `debug_pc_out[31:0]`: Processor program counter.
- `debug_writeback_data_out[31:0]`: Register write-back data.

These outputs provide observability of processor execution during verification.

### 5.2 Instruction ROM Fallback

The original simulation instruction memory uses file-based initialization.

For synthesis, a separate case-based ROM implementation is generated using:

```bash
python3 synth/gen_rom.py program/program.hex synth/instruction_memory_rom.v
```

The generated ROM is used only in the synthesis flow. The simulation RTL remains unchanged.

### 5.3 Original Program Synthesis

Run:

```bash
yosys -s synth/synth.ys
```

Output:

```text
synth/riscv_top_sky130.v
```

### 5.4 Extended Program Synthesis

A separate synthesis configuration is used for `program_extra.hex`.

Generate the extended ROM:

```bash
python3 synth/gen_rom.py program/program_extra.hex synth/instruction_memory_rom_extra.v
```

Run:

```bash
yosys -s synth/synth_extra.ys
```

Output:

```text
synth/riscv_top_sky130_extra.v
```

The original and extended synthesis configurations are maintained separately to avoid overwriting either implementation.

### 5.5 Synthesis Reports

The synthesis logs and reports are retained under `synth/`.

The extended synthesis completed with:
- SKY130HD technology mapping.
- Three Yosys structural checks reporting zero problems.
- No matching generic Yosys internal cell types in the mapped netlist.
- No instantiated `sky130_fd_sc_hd__fa_` cells found by the reported netlist check.

ABC emitted multi-output-cell and combinational-network warnings during mapping. These were recorded in the synthesis log and should not be interpreted as functional verification results.

## 6. Functional Gate-Level Simulation (GLS)

Functional GLS was performed on the SKY130HD technology-mapped processor netlist.

### 6.1 Simulation Environment

- Simulator: Icarus Verilog (`iverilog`, `vvp`)
- Technology: SKY130HD
- Functional standard-cell models:
  - `sim/sky130/primitives.v`
  - `sim/sky130/sky130_fd_sc_hd.v`
- GLS configuration: `FUNCTIONAL`
- Top module: `riscv_top`

### 6.2 Extended Program GLS

The extended-program mapped netlist is maintained at:

```text
synth/GLS_extended_netlist/riscv_top_sky130_extra.v
```

Compile:

```bash
iverilog -g2012 -DFUNCTIONAL -DGLS \
  -s tb_riscv_trace \
  -o sim/gls_extra_trace.vvp \
  sim/sky130/primitives.v \
  sim/sky130/sky130_fd_sc_hd.v \
  synth/GLS_extended_netlist/riscv_top_sky130_extra.v \
  tb/tb_riscv_trace_extra.v
```

Run:

```bash
vvp sim/gls_extra_trace.vvp
```

### 6.3 RTL Reference Simulation

Compile:

```bash
iverilog -g2012 \
  -s tb_riscv_trace \
  -o sim/rtl_extra_trace.vvp \
  rtl/*.v \
  tb/tb_riscv_trace_extra.v
```

Run:

```bash
vvp sim/rtl_extra_trace.vvp
```

### 6.4 RTL-versus-GLS Comparison

The RTL reference and gate-level traces were generated using the same extended program and a 40-cycle observation window.

Compared observable signals:
- Program counter (`pc`)
- Register write-back data (`writeback_data`)

The CSV traces were compared cycle by cycle.

### 6.5 Extended GLS Results

| Verification Check | Result |
|---|---|
| Extended RTL simulation | PASS |
| Extended SKY130HD functional GLS | PASS |
| RTL trace length | 40 cycles |
| GLS trace length | 40 cycles |
| PC comparison | 40/40 matched |
| Write-back comparison | 40/40 matched |
| Trace mismatches | 0 |
| X/Z values on observed outputs | None detected |

**Result:** The extended RTL and SKY130HD gate-level simulations produced matching PC and write-back traces across all 40 observed cycles.

### 6.6 Original GLS Results

The original program was also compared between RTL and gate-level simulation.

| Verification Check | Result |
|---|---|
| RTL simulation | PASS |
| Functional GLS | PASS |
| Cycle-by-cycle comparison | 25/25 matched |
| PC comparison | PASS |
| Write-back comparison | PASS |
| X/Z values on observed outputs | None detected |

## 7. Module-Level Regression Testing

Regression testing was performed using the existing module-level testbenches.

Reported results:
- 20 module-level testbenches passed.
- Forwarding and hazard integration tests passed.
- Data forwarding and forwarding priority were tested.
- Load-use stalls and pipeline recovery were tested.

Logs and results are maintained under:

```text
sim/module_results/
```

The recorded regression results are available in:

```text
sim/module_results/results.csv
```

## 8. Verification Scope and Limitations

The verification establishes functional agreement between the RTL reference and the technology-mapped gate-level implementation for the tested programs and observed outputs.

The following were not performed as part of the reported functional GLS verification:

- SDF-annotated timing simulation.
- Static timing analysis signoff.
- Formal equivalence checking.
- Exhaustive comparison of all internal signals.
- Exhaustive testing of every possible instruction sequence.

Functional GLS does not establish timing closure or physical signoff.

The processor implements only the specified instruction subset. Branch instructions are not supported.

## 9. Physical Design

Physical implementation is the next project stage.

The intended RTL-to-GDSII flow includes:

1. Floorplanning.
2. Power distribution network planning.
3. Standard-cell placement.
4. Clock Tree Synthesis.
5. Global routing.
6. Detailed routing.
7. Timing analysis and physical verification.
8. GDSII generation.

Physical-design completion, timing closure and signoff results must be documented only after the corresponding stages have actually been executed and verified.

## 10. Project Status

| Workstream | Status |
|---|---|
| RTL implementation | Completed |
| Baseline simulation | Completed |
| SKY130HD synthesis | Completed |
| Extended-program synthesis | Completed |
| Functional GLS | Completed for reported test programs |
| Module-level regression | Passed, 20 testbenches |
| Physical design | Pending |
| Final documentation | Pending |

---

**Project:** SIP 4.0 — RV32I 5-Stage Pipelined Processor

**Technology:** SkyWater SKY130HD

**Synthesis:** Yosys

**Gate-Level Simulation:** Icarus Verilog
