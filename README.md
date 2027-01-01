# RTL-to-GDSII Implementation of a 32-bit Five-Stage Pipelined RISC-V RV32I Processor

**SIP 4.0 | IEEE CASS Bangalore Chapter | Team Si-Dwellers**

A modular 32-bit, five-stage pipelined RISC-V processor implementing a selected subset of the RV32I base integer instruction set, designed using Verilog HDL and taken through synthesis and ASIC physical implementation using Yosys, SKY130HD and OpenROAD.

The project focuses on processor microarchitecture, data hazard resolution, RTL verification, technology mapping and physical implementation, culminating in GDSII generation and physical verification.

> **Implementation status:** GDSII generated | DRC passed | LVS pending.

---

## 1. Project Overview

This project implements a 32-bit, five-stage, in-order pipelined processor based on the RISC-V RV32I architecture.

The processor is divided into five stages:

1. **Instruction Fetch (IF):** Fetches instructions from instruction memory and updates the program counter.
2. **Instruction Decode (ID):** Decodes instructions, reads source registers and generates immediate values and control signals.
3. **Execute (EX):** Performs arithmetic and logical operations using the ALU.
4. **Memory Access (MEM):** Performs load and store operations.
5. **Write Back (WB):** Writes the ALU result or memory data into the destination register.

Four pipeline registers separate the stages: IF/ID, ID/EX, EX/MEM and MEM/WB.

To handle data dependencies, the processor incorporates:
- EX/MEM and MEM/WB forwarding.
- Forwarding priority logic.
- Load-use hazard detection.
- Pipeline stalling and bubble insertion.
- Register-file write-through.

The RTL is implemented in Verilog and mapped to the SkyWater SKY130HD standard-cell library. The physical implementation uses OpenROAD.

**Scope clarification:** This processor implements a selected RV32I instruction subset. It is not a fully RV32I-compliant processor.

## 2. Processor Specifications

| Parameter | Specification |
|---|---|
| Architecture | RISC-V |
| Instruction set | Selected RV32I subset |
| Processor type | Five-stage in-order pipeline |
| Data width | 32 bits |
| Address width | 32 bits |
| Program counter | 32 bits |
| General-purpose registers | 32 (x0–x31) |
| Register width | 32 bits |
| HDL | Verilog |
| Pipeline stages | IF, ID, EX, MEM, WB |
| Pipeline registers | IF/ID, ID/EX, EX/MEM, MEM/WB |
| Target technology | SKY130HD |
| Synthesis tool | Yosys |
| Physical-design tool | OpenROAD |
| Simulation | Icarus Verilog |
| Waveform viewer | GTKWave |

### Supported Instructions

| Instruction class | Instructions |
|---|---|
| R-type arithmetic | ADD, SUB |
| R-type logical | AND, OR, XOR |
| I-type arithmetic | ADDI |
| Load | LW |
| Store | SW |

Branch and jump instructions, CSR access, exceptions and interrupts are not implemented.

## 3. Microarchitecture

### 3.1 Five-Stage Pipeline

The processor uses the conventional five-stage pipeline architecture.

| Stage | Function |
|---|---|
| IF | Instruction fetch and PC update |
| ID | Instruction decoding, register read and immediate generation |
| EX | ALU operation and operand selection |
| MEM | Data-memory access |
| WB | Register write-back |

The pipeline registers carry the necessary data and control information between stages. The IF/ID register supports stall holds, while the ID/EX register supports bubble insertion.

### 3.2 Data Forwarding Unit

The forwarding unit resolves read-after-write (RAW) dependencies by bypassing results from later pipeline stages to the Execute stage.

It supports two forwarding sources:

- **EX/MEM:** Most recent preceding instruction's ALU result.
- **MEM/WB:** Earlier instruction's write-back data.

The forwarding selection encoding is:

| Select | Source |
|---|---|
| `00` | Original ID/EX operand |
| `10` | EX/MEM ALU result |
| `01` | MEM/WB write-back data |

EX/MEM forwarding takes priority over MEM/WB forwarding when both match. Register x0 is excluded from forwarding.

The forwarded second operand also supplies the store-data path, allowing store instructions to use recently generated register values.

### 3.3 Hazard Detection and Pipeline Interlocking

The hazard detection unit handles load-use dependencies.

When an instruction in ID/EX is a load and its destination register matches a source register actually used by the instruction in IF/ID:

1. The PC update is disabled.
2. The IF/ID register is held.
3. A bubble is inserted into ID/EX.
4. The load advances through the pipeline.
5. The dependent instruction receives the loaded value through forwarding.

The hazard detector accounts for source-register usage by the implemented instruction subset. General branch and control-hazard handling are outside the current implementation.

---

## 4. Team and Module Ownership

| Team member | Responsibility | Primary modules |
|---|---|---|
| Rachana Prasanna Hegde | Instruction Fetch | `program_counter`, `pc_adder`, `instruction_memory`, `if_id_register` |
| Deetya Mohan | Decode and forwarding | `instruction_decoder`, `register_file`, `immediate_generator`, `control_unit`, `forwarding_unit` |
| B G Suravi | Execute and pipeline integration | `alu`, `alu_input_select`, `id_ex_register`, `ex_mem_register` |
| Shaikh Samia Sulthana | Memory, Write-Back and hazard handling | `data_memory`, `mem_wb_register`, `write_back_logic`, `hazard_detection_unit` |
| Shared | Integration and implementation | `riscv_top`, testbenches, synthesis and physical design |

## 5. Repository Structure

```text
RV32I-5-stage-Pipeline/
│
├── rtl/
│   ├── alu.v
│   ├── alu_input_select.v
│   ├── control_unit.v
│   ├── data_memory.v
│   ├── decode_stage.v
│   ├── ex_mem_register.v
│   ├── forwarding_mux.v
│   ├── forwarding_unit.v
│   ├── hazard_detection_unit.v
│   ├── id_ex_register.v
│   ├── if_id_register.v
│   ├── immediate_generator.v
│   ├── instruction_decoder.v
│   ├── instruction_memory.v
│   ├── mem_wb_register.v
│   ├── pc_adder.v
│   ├── program_counter.v
│   ├── register_file.v
│   ├── riscv_top.v
│   └── write_back_logic.v
│
├── tb/
│   ├── m1/
│   ├── m2/
│   ├── m3/
│   ├── m4/
│   ├── tb_forwarding_hazard_integration.v
│   ├── tb_riscv_top.v
│   ├── tb_riscv_top_extra.v
│   ├── tb_riscv_trace.v
│   └── tb_riscv_trace_extra.v
│
├── program/
│   ├── program.hex
│   └── program_extra.hex
│
├── sim/
│   ├── module_results/
│   ├── sky130/
│   ├── m1/
│   ├── m2/
│   ├── m3/
│   ├── m4/
│   └── simulation logs and trace files
│
├── synth/
│   ├── GLS_extended_netlist/
│   ├── gen_rom.py
│   ├── synth.ys
│   ├── synth_extra.ys
│   ├── synthesis_summary.txt
│   ├── riscv_top_sky130.v
│   └── riscv_top_sky130_extra.v
│
├── PNR/
│   ├── Logs/
│   │   ├── floorplan/
│   │   ├── Place/
│   │   └── CTS/
│   ├── Reports/
│   ├── Results/
│   └── TCL/
│
├── 4_route.def
├── 4_route.odb
├── 4_route.sdc
├── 4_route.v
│
└── README.md
```

---

## 6. RTL Simulation and Functional Verification

### 6.1 Requirements

- Icarus Verilog
- GTKWave (optional)
- Python 3 (for instruction ROM generation)
- Yosys (for synthesis)

### 6.2 Baseline RTL Simulation

From the repository root:

```bash
iverilog -g2001 -o sim/top.vvp rtl/*.v tb/tb_riscv_top.v
vvp sim/top.vvp
```

### 6.3 Extended RTL Simulation

```bash
iverilog -g2001 -o sim/top_extra.vvp rtl/*.v tb/tb_riscv_top_extra.v
vvp sim/top_extra.vvp
```

The instruction memory initialization files are maintained under `program/`.

### 6.4 Verification Strategy

Verification was performed progressively:

1. Module-level verification of individual processor blocks.
2. Integration verification of the forwarding and hazard-handling logic.
3. Top-level RTL simulation using baseline and extended programs.
4. Functional gate-level simulation using SKY130HD standard-cell models.
5. Cycle-by-cycle comparison of selected RTL and GLS outputs.

### 6.5 Module-Level Verification

| Verification item | Result |
|---|---|
| Module-level testbench entries | 20 |
| Passed entries | 20 |
| Forwarding and hazard integration | PASS |
| Load-use stall behaviour | PASS |
| Forwarding priority | Tested |
| Store-data forwarding | Tested |
| x0 protection | Tested |
| Stall recovery | Tested |

Regression results are maintained in:

```text
sim/module_results/results.csv
```

The integration test log is:

```text
sim/tb_forwarding_hazard_integration.log
```

### 6.6 Functional Gate-Level Simulation

Functional GLS was performed using the SKY130HD mapped netlist and functional standard-cell models.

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

### 6.7 RTL-versus-GLS Results

| Verification check | Result |
|---|---|
| Extended RTL simulation | PASS |
| Extended functional GLS | PASS |
| Observation window | 40 cycles |
| PC comparison | 40/40 matched |
| Write-back comparison | 40/40 matched |
| Trace mismatches | 0 |
| X/Z values on observed outputs | None detected |
| Baseline comparison | 25/25 matched |

The comparisons establish functional agreement for the selected programs and observed signals.

**Verification limitation:** GLS was functional and did not use SDF timing annotation. These results do not establish timing closure, formal equivalence or exhaustive instruction-sequence coverage.

---

## 7. Logic Synthesis — SKY130HD

### 7.1 Synthesis Environment

| Parameter | Configuration |
|---|---|
| Synthesis tool | Yosys |
| Technology | SkyWater SKY130HD |
| Standard-cell library | `sky130_fd_sc_hd__tt_025C_1v80.lib` |
| Top module | `riscv_top` |

The simulation instruction memory uses file-based initialization. A separate case-based ROM is generated for synthesis.

### 7.2 Generate the Instruction ROM

Baseline configuration:

```bash
python3 synth/gen_rom.py program/program.hex synth/instruction_memory_rom.v
```

Extended configuration:

```bash
python3 synth/gen_rom.py program/program_extra.hex synth/instruction_memory_rom_extra.v
```

### 7.3 Run Synthesis

Baseline:

```bash
yosys -s synth/synth.ys
```

Extended:

```bash
yosys -s synth/synth_extra.ys
```

The baseline and extended configurations are maintained separately.

### 7.4 Synthesis Results

| Metric | Principal configuration | Extended configuration |
|---|---:|---:|
| Mapped cell area | 140,511.011 µm² | 140,831.3184 µm² |
| Mapped cell count | 8,301 | Not separately reported |
| Technology | SKY130HD | SKY130HD |
| Structural checks | 3 checks, 0 problems | 3 checks, 0 problems |

The data memory and register file are the dominant area contributors, accounting for approximately 88.4% of the extended mapped cell area.

The synthesis logs contain ABC mapping warnings. The reported structural checks found no problems; these facts should be considered separately.

Detailed outputs are available under:

```text
synth/
```

---

## 8. ASIC Physical Design

The processor was taken through the OpenROAD physical-design flow using the SKY130HD technology.

The implementation stages include:

1. Floorplanning and core-area definition.
2. Power distribution network planning.
3. Standard-cell placement.
4. Clock Tree Synthesis.
5. Routing.
6. GDSII generation.
7. Physical verification.

### 8.1 Physical Design Metrics

| Metric | Reported result |
|---|---:|
| Die dimensions | 612.685 × 612.685 µm |
| Core area | 349,705.395 µm² |
| Initial mapped cell area | 140,511.011 µm² |
| Floorplan utilization | 40.2% |
| Placement utilization | 43% |
| Placement HPWL | 243,136.4 → 270,772.7 µm |
| Placement WNS | −0.040 ns |
| CTS setup slack | +0.068 ns |
| CTS hold slack | +0.198 ns |
| CTS setup skew | 0.33 ns |
| Estimated CTS power | 29.9 mW |
| CTS utilization | 46% |

The reported placement HPWL increase is approximately 11% after legalization. HPWL is an estimate of interconnect length and is not the same as routed wirelength.

The critical setup path in the CTS report passes through forwarding selection, the ALU and the EX/MEM pipeline register. This identifies the Execute-stage combinational path as a potential timing-optimization target.

The reported power is an estimate from the CTS stage, not measured silicon power.

### 8.2 Routing Artifacts

Routing-stage outputs include:

```text
4_route.def
4_route.odb
4_route.sdc
4_route.v
```

Additional implementation logs, reports and TCL scripts are maintained under:

```text
PNR/Logs/
PNR/Reports/
PNR/Results/
PNR/TCL/
```

### 8.3 GDSII and Physical Verification Status

| Stage | Status |
|---|---|
| RTL design | Completed |
| Logic synthesis | Completed |
| Floorplanning | Completed |
| Placement | Completed |
| Clock Tree Synthesis | Completed |
| Routing | Completed |
| GDSII generation | Completed |
| Design Rule Check (DRC) | **Passed** |
| Layout Versus Schematic (LVS) | **Pending** |

The GDSII layout has been generated and the reported DRC verification has passed.

LVS is currently pending. Consequently, final layout-to-netlist correspondence has not yet been established.

**Physical signoff is not yet complete.** DRC completion alone does not establish tapeout readiness. The LVS result must be completed and reviewed before claiming full physical signoff.

---

## 9. Applications

The processor provides a practical platform for:

- Understanding five-stage pipelined processor architecture.
- Studying RAW dependencies and data forwarding.
- Demonstrating load-use hazard detection and pipeline interlocking.
- Learning modular Verilog RTL design and testbench development.
- Exploring synthesis and standard-cell technology mapping.
- Understanding open-source ASIC physical-design workflows.
- Experimenting with memory architecture and processor area/timing optimization.

The design is intended for educational and research-prototype use. It is not qualified for commercial, automotive or safety-critical deployment.

## 10. Limitations and Future Work

Current limitations include:

- Limited instruction support compared with the complete RV32I specification.
- No branch or jump instructions.
- No control-hazard handling.
- No CSR, exception or interrupt support.
- Directed simulation rather than exhaustive verification.
- Functional GLS without SDF timing annotation.
- LVS verification still pending.

Potential future work includes:

- Extending instruction support towards full RV32I.
- Adding branch and jump support with pipeline flush mechanisms.
- Expanding verification using assertions, constrained-random tests and formal methods.
- Optimizing the forwarding-to-ALU-to-EX/MEM critical path.
- Evaluating SRAM macros or alternative memory architectures.
- Completing LVS and documenting final physical signoff.

---

## 11. Project Status Summary

| Workstream | Status |
|---|---|
| Processor RTL | Completed |
| Five-stage pipeline integration | Completed |
| Data forwarding | Implemented and tested |
| Load-use hazard detection | Implemented and tested |
| Module-level verification | 20/20 PASS |
| Forwarding/hazard integration | PASS |
| Functional GLS | Completed for reported programs |
| SKY130HD synthesis | Completed |
| Floorplanning and placement | Completed |
| Clock Tree Synthesis | Completed |
| Routing | Completed |
| GDSII generation | Completed |
| DRC | Passed |
| LVS | Pending |

---

## 12. References

1. A. Waterman, *Design of the RISC-V Instruction Set Architecture*, Ph.D. dissertation, University of California, Berkeley, 2016.
2. W. P. Kiat et al., “A comprehensive analysis on data hazard for RISC32 5-stage pipeline processor,” in *Proc. 31st IEEE Int. Conf. Advanced Information Networking and Applications Workshops*, 2017.
3. Y. He et al., “A method to detect hazards in pipeline processor,” *MATEC Web of Conferences*, vol. 139, 2017.
4. V. Herdt et al., “Verifying instruction set simulators using coverage-guided fuzzing,” in *Proc. Design, Automation & Test in Europe Conference*, 2019.
5. C. Wolf and J. Glaser, “Yosys—A free Verilog synthesis suite,” in *Proc. Austrochip Workshop on Microelectronics*, 2013.
6. T. Ajayi et al., “Toward an open-source digital flow: First learnings from the OpenROAD project,” in *Proc. 56th ACM/IEEE Design Automation Conference*, 2019.

---

**Project:** RTL-to-GDSII Implementation of a 5-Stage Pipelined RISC-V RV32I Processor

**Team:** Si-Dwellers

**Programme:** Student Internship Program 4.0 — IEEE CASS Bangalore Chapter

**Institution:** Nitte Meenakshi Institute of Technology, Bengaluru

**Technology:** SkyWater SKY130HD

**Physical verification:** DRC passed; LVS pending.
