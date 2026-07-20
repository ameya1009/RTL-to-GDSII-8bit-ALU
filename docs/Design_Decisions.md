# Architectural and Engineering Design Decisions

## 1. Synchronous vs. Asynchronous Interfaces

**Decision:** The ALU is strictly synchronous, featuring registered inputs and registered outputs.

**Rationale:**
While a purely combinational ALU might seem desirable for "zero-latency" operations, embedding a deep combinational block within a larger SoC without registered boundaries is a recipe for timing closure failure.
*   **Timing Predictability:** Registering inputs and outputs creates hard timing boundaries. When synthesizing the ALU, the static timing analysis (STA) tool (PrimeTime) only needs to analyze the reg-to-reg paths internal to the ALU. This isolates the ALU's critical path from the logic of the driving or receiving blocks.
*   **Glitch Suppression:** Combinational logic inevitably produces glitches (hazards) as signals propagate through varying path delays. Registering the outputs ensures that downstream logic only sees stable, settled values, drastically reducing dynamic power consumption caused by unnecessary toggling.

## 2. Choice of Adder Architecture

**Decision:** Ripple Carry Adder (RCA) implementation via behavioral `+` operator.

**Rationale:**
For an 8-bit datapath in a modern technology node (e.g., 28nm or smaller), the delay of an RCA is sufficiently small that it rarely constitutes the bottleneck for typical target frequencies (e.g., 100-500 MHz).
*   **Area/Power Efficiency:** The RCA is the most area-efficient and lowest-leakage adder topology.
*   **Synthesis Tool Efficacy:** Modern synthesis tools (Design Compiler) are exceptionally adept at optimizing behavioral arithmetic (`assign sum = a + b + cin`). DC's DesignWare library contains highly optimized implementations. If the SDC constraints demand a faster adder (e.g., Carry Lookahead or Brent-Kung), the synthesis tool will automatically map to a faster, larger architecture. Hardcoding a structural CLA in RTL often yields worse results than letting the tool do its job.

## 3. Opcode Encoding

**Decision:** Dense binary encoding (4-bit) for opcodes, expanding to 16 instructions.

**Rationale:**
*   **Datapath Width:** A 4-bit opcode perfectly aligns with a standard 8-bit instruction word, allowing for a 4-bit immediate or register specifier in a minimal CPU architecture.
*   **Decode Complexity:** While one-hot encoding simplifies decoding logic (reducing critical path in the decoder), it consumes excessive routing resources and bits. The synthesis tool will optimize the dense 4-bit decode into minimal levels of logic (often just a lookup table or a 4-to-16 decoder structure).

## 4. Reset Strategy

**Decision:** Asynchronous, active-low reset (`rst_n`).

**Rationale:**
*   **Industry Standard:** Active-low resets are ubiquitous in industry libraries because low-side drivers (NMOS) are stronger and faster than high-side drivers (PMOS).
*   **Asynchronous vs. Synchronous:** Asynchronous resets ensure the system can be brought to a known state even in the absence of a running clock (crucial for power-on sequencing). However, they must be properly synchronized at the system level (using a reset synchronizer) to prevent recovery/removal timing violations upon reset de-assertion.

## 5. Shift Implementation

**Decision:** Simple 1-bit logical shifts (Left/Right) via multiplexing.

**Rationale:**
A full barrel shifter (capable of shifting $N$ bits in a single cycle) requires significant area and routing resources ($O(N \log N)$ multiplexers). For a simple microcontroller ALU, 1-bit shifts are sufficient and vastly reduce the area footprint. Multi-bit shifts must be implemented in software via multiple instructions.
