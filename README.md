<div align="center">

# Industrial-Grade 8-bit Synchronous ALU (RTL-to-GDSII)

**An ASIC design portfolio project demonstrating RTL, testbenches, Synopsys synthesis/PnR scripts, and timing constraints for an 8-bit synchronous ALU.**

[![RTL](https://img.shields.io/badge/Language-SystemVerilog%20%2F%20Verilog-blue?style=for-the-badge)](rtl/alu_top.v)
[![CI: Verilator / Icarus](https://github.com/ameya1009/RTL-to-GDSII-8bit-ALU/actions/workflows/ci.yml/badge.svg)](.github/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)

</div>

---

## Executive Summary

### What was built?
A parameterized 8-bit Synchronous Arithmetic Logic Unit (`WIDTH = 8`, registered inputs and outputs in [`rtl/alu_top.v`](rtl/alu_top.v)) with a modular combinational core ([`rtl/alu.v`](rtl/alu.v)), opcode decoder ([`rtl/opcode_decoder.v`](rtl/opcode_decoder.v)), and flag generator ([`rtl/flag_generator.v`](rtl/flag_generator.v)) supporting 17 discrete operations (`0x00`–`0x10`).

### Tools Targeted
- **RTL & Verification:** SystemVerilog/Verilog (`logic`, `always_comb`, `always_ff`), Synopsys VCS/Verdi command templates ([`simulation/`](simulation/)), and open-source Verilator / Icarus Verilog (`-g2012`) lint checks in CI.
- **Synthesis, PnR & STA Scripts:** Synopsys Design Compiler ([`scripts/dc_run.tcl`](scripts/dc_run.tcl)), IC Compiler II ([`scripts/icc2_run.tcl`](scripts/icc2_run.tcl)), PrimeTime ([`scripts/pt_run.tcl`](scripts/pt_run.tcl)), and SDC constraints ([`constraints/alu.sdc`](constraints/alu.sdc)).

---

## Design & Verification Parameters (Verified from Source)

| Parameter / Reference | Configured / Tracked Value | Source |
| :--- | :--- | :--- |
| **Data Width (`WIDTH`)** | `8` bits (parameterized) | [`rtl/alu_top.v`](rtl/alu_top.v) |
| **Total Modules** | `4` (`alu_top`, `alu`, `opcode_decoder`, `flag_generator`) | [`rtl/`](rtl/) |
| **Supported Opcodes** | `17` (`0x00` `PASS_A` .. `0x10` `CMP`) | [`rtl/opcode_decoder.v`](rtl/opcode_decoder.v) |
| **SDC Target Clock** | `500 MHz` (`2.0 ns` period) | [`constraints/alu.sdc`](constraints/alu.sdc) |
| **Self-Checking TB Iterations** | `NUM_ITERATIONS = 5000` (randomized) + directed tests | [`tb/self_checking_tb.v`](tb/self_checking_tb.v), [`tb/alu_tb.v`](tb/alu_tb.v) |
| **Sample EDA Reports** | Sample/mocked `tsmc28_typ` reports (`333.78` cell area, `+1.29 ns` slack at `2.00 ns`, `0.207 mW` dynamic power) — Synopsys PDK runs require external licenses | [`reports/`](reports/) |

---

## Architecture & Datapath

The ALU wraps combinational arithmetic, logic, and shift/rotate paths between synchronous input and output registers clocked on `clk_i` with active-low `resetn_i` and `valid_i`/`valid_o` handshaking.

```mermaid
graph TD
    CLK((Clock)) --> InReg
    CLK --> OutReg

    subpath1["A_in, B_in, Opcode"] --> InReg[Input Registers]
    InReg --> Dec[Opcode Decoder]
    InReg --> DP[ALU Datapath]

    Dec -- Control Signals --> DP
    Dec -- Control Signals --> FG[Flag Generator]

    DP -- Result --> FG
    DP -- Result --> OutReg[Output Registers]
    FG -- Flags --> OutReg

    OutReg --> subpath2["Result_out, Flags_out"]
```

---

## Supported Operations (`rtl/opcode_decoder.v`)

The ALU implements a 5-bit opcode (`opcode_i[4:0]`) matching [`rtl/opcode_decoder.v`](rtl/opcode_decoder.v) and [`tb/self_checking_tb.v`](tb/self_checking_tb.v):

| Opcode (Hex) | Mnemonic | Operation | Flags Affected |
| :---: | :--- | :--- | :--- |
| `0x00` | **PASS_A** | `Result = A` | N, Z, P |
| `0x01` | **PASS_B** | `Result = B` | N, Z, P |
| `0x02` | **ADD** | `Result = A + B` | C, V, N, Z, P |
| `0x03` | **SUB** | `Result = A - B` | B, V, N, Z, P |
| `0x04` | **INC** | `Result = A + 1` | C, V, N, Z, P |
| `0x05` | **DEC** | `Result = A - 1` | B, V, N, Z, P |
| `0x06` | **AND** | `Result = A & B` | N, Z, P |
| `0x07` | **OR** | `Result = A \| B` | N, Z, P |
| `0x08` | **XOR** | `Result = A ^ B` | N, Z, P |
| `0x09` | **XNOR** | `Result = ~(A ^ B)` | N, Z, P |
| `0x0A` | **NOT** | `Result = ~A` | N, Z, P |
| `0x0B` | **SHL** | Logical Shift Left (`A << 1`) | C, N, Z, P |
| `0x0C` | **SHR** | Logical Shift Right (`A >> 1`) | C, N, Z, P |
| `0x0D` | **SAR** | Arithmetic Shift Right (`$signed(A) >>> 1`) | C, N, Z, P |
| `0x0E` | **ROL** | Rotate Left | C, N, Z, P |
| `0x0F` | **ROR** | Rotate Right | C, N, Z, P |
| `0x10` | **CMP** | Compare `A` and `B` (`Result = 0`, sets flags) | B, V, N, Z, P |

---

## Repository Structure

```text
RTL-to-GDSII-8bit-ALU/
├── .github/             # CI workflow, issue/PR templates, code of conduct
├── constraints/         # Synopsys Design Constraints (alu.sdc)
├── docs/                # Architecture, verification, STA, and physical design docs
├── reports/             # Sample/mocked PPA & timing reports
├── rtl/                 # SystemVerilog/Verilog RTL source files
├── scripts/             # TCL script templates for DC, ICC2, and PrimeTime
├── simulation/          # VCS/Verdi command reference files
└── tb/                  # Directed, self-checking, and randomized testbenches
```

---

## ASIC Implementation Flow & Lint Checks

1. **Open-Source Lint (CI):** Run Verilator / Icarus Verilog (`-g2012`):
   ```bash
   verilator --lint-only --top-module alu_top rtl/opcode_decoder.v rtl/flag_generator.v rtl/alu.v rtl/alu_top.v
   iverilog -g2012 -Wall -tnull rtl/opcode_decoder.v rtl/flag_generator.v rtl/alu.v rtl/alu_top.v
   ```
2. **RTL Simulation:** Command references for Synopsys VCS/Verdi are in [`simulation/vcs_commands.txt`](simulation/vcs_commands.txt) and [`simulation/verdi_commands.txt`](simulation/verdi_commands.txt).
3. **Logic Synthesis / PnR / STA:** TCL templates are in [`scripts/dc_run.tcl`](scripts/dc_run.tcl), [`scripts/icc2_run.tcl`](scripts/icc2_run.tcl), and [`scripts/pt_run.tcl`](scripts/pt_run.tcl).

---

## Documentation Index

- [Architecture & Microarchitecture](docs/Architecture.md)
- [Design Decisions & Trade-offs](docs/Design_Decisions.md)
- [ASIC RTL-to-GDSII Flow](docs/ASIC_Flow.md)
- [Verification Methodology](docs/Verification.md)
- [Static Timing Analysis (STA)](docs/Timing_Analysis.md)
- [Physical Design (Floorplan to Routing)](docs/Physical_Design.md)
- [Engineering Challenges](docs/Engineering_Challenges.md)
- [Lessons Learned](docs/Lessons_Learned.md)
- [Future Work & Scaling](docs/Future_Work.md)
- [References](docs/References.md)
