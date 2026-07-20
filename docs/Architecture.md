# 8-bit Synchronous ALU Architecture

## Overview

The 8-bit Synchronous Arithmetic Logic Unit (ALU) is the computational core of our datapath. Architected for robust operation in deep submicron technology nodes, this design prioritizes deterministic timing, predictable synthesis outcomes, and balanced critical paths over raw combinational depth reduction, characteristic of highly pipelined superscalar execution units. It implements a fully synchronous interface, registering both inputs and outputs to ensure clean timing boundaries and ease integration into larger SoC fabrics.

## High-Level Block Diagram

The architecture is partitioned into four primary functional blocks: Input Registration, Instruction Decode, Execution Core (Arithmetic and Logic), and Output Registration.

```mermaid
block-beta
  columns 4
  
  space:4
  
  InReg["Input Registers (A, B, Opcode)"]
  Decode["Opcode Decoder"]
  ExecCore["Execution Core (Adder, Logic, Shifter)"]
  OutReg["Output Registers (Result, Flags)"]
  
  InReg --> Decode
  InReg --> ExecCore
  Decode --> ExecCore
  ExecCore --> OutReg
```

## Datapath Details

### 1. Registration Stage
All inputs (`clk`, `rst_n`, `operand_a[7:0]`, `operand_b[7:0]`, `opcode[3:0]`) are sampled on the rising edge of `clk`. `rst_n` is an asynchronous, active-low reset. In a production environment, this reset would be synchronized to the local clock domain to prevent recovery/removal violations.

### 2. Execution Core

The Execution Core is a purely combinational block evaluated immediately following the input registration stage. It is subdivided into:

*   **Arithmetic Unit:** A Ripple Carry Adder (RCA) structure is utilized for this 8-bit iteration. While a Carry Lookahead Adder (CLA) or Prefix Adder (e.g., Kogge-Stone) would yield superior latency, the area and power overhead for an 8-bit width typically does not justify the complexity unless the target frequency exceeds the FO4 delay limits of the standard cell library for a simple RCA.
*   **Logic Unit:** Implements bitwise operations (AND, OR, XOR, NOT). These are typically single-stage gates post-synthesis, representing the fastest paths in the ALU.
*   **Shift/Rotate Unit:** A barrel shifter is omitted to save area. Shifts are constrained to logical left/right shifts by 1 bit, implemented via simple multiplexing.

### 3. Status Flags

The ALU generates four standard condition codes (flags):
*   **Zero (Z):** Asserted when the 8-bit result is `8'h00`. Implemented as an 8-input NOR gate.
*   **Negative (N):** A direct tap of the most significant bit (`result[7]`).
*   **Carry (C):** The carry-out from the most significant bit of the arithmetic operations (Addition, Subtraction).
*   **Overflow (V):** Asserts when two's complement arithmetic overflows the 8-bit boundary. Calculated as `C_in[7] XOR C_out[7]`.

## Instruction Set Architecture (ISA) Mapping

The 4-bit `opcode` provides 16 possible instructions. The decoding logic uses a one-hot or minimal-depth encoding synthesized from a `case` statement to drive the multiplexers selecting the final result.

| Opcode | Mnemonic | Operation | Description |
| :--- | :--- | :--- | :--- |
| `0000` | NOP | `Out = 0` | No Operation (Output cleared) |
| `0001` | ADD | `Out = A + B` | Arithmetic Add |
| `0010` | SUB | `Out = A - B` | Arithmetic Subtract |
| `0011` | AND | `Out = A & B` | Bitwise AND |
| `0100` | OR | `Out = A \| B` | Bitwise OR |
| `0101` | XOR | `Out = A ^ B` | Bitwise XOR |
| `0110` | NOT | `Out = ~A` | Bitwise Invert (Operand A) |
| `0111` | LSL | `Out = A << 1` | Logical Shift Left |
| `1000` | LSR | `Out = A >> 1` | Logical Shift Right |
| `1001-1111` | RSV | `Out = 8'hXX` | Reserved |

## Critical Path Considerations

In this architecture, the critical path (the longest combinational delay) will invariably lie within the `ADD`/`SUB` operations. Specifically, the path from the registered inputs through the worst-case carry propagation of the adder to the final multiplexer stage and into the output registers dictates the maximum operational frequency ($F_{max}$).

```mermaid
graph TD
    A[Reg A/B/Opcode] --> B[Ripple Carry Adder]
    B --> C[Result Mux]
    C --> D[Reg Out]
    style B stroke:#f66,stroke-width:2px,stroke-dasharray: 5 5
```
*Figure 1: Highlighted Critical Path*
