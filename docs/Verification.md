# Verification Methodology

## The Philosophy of Verification

In professional ASIC development, verification typically consumes 70% of the project lifecycle. A bug found in RTL costs hours; a bug found in silicon costs millions of dollars (a "respin"). Our verification strategy for the 8-bit ALU utilizes a constrained-random, self-checking testbench methodology, a precursor to formal UVM (Universal Verification Methodology) environments.

## Testbench Architecture

The testbench (`tb_alu.sv`) is written in SystemVerilog, leveraging its advanced OOP and randomization features.

### 1. The Generator / Stimulus
Rather than manually writing directed tests (e.g., `A=5, B=3, Op=ADD`), we utilize SystemVerilog's `std::randomize()` to generate millions of stimulus vectors. We apply constraints to ensure meaningful corner cases are hit frequently (e.g., maximum values, zero values, alternating bit patterns).

### 2. The Golden Reference Model (Predictor)
A critical component is the "Golden Model." This is a high-level, behavioral implementation of the ALU written in SystemVerilog (or C/C++ via DPI). It is designed for absolute correctness, not synthesizability.
For every randomized stimulus vector generated, it is fed simultaneously to:
1.  The RTL Design Under Test (DUT).
2.  The Golden Reference Model.

### 3. The Scoreboard (Checker)
The scoreboard captures the output from the DUT and the output from the Reference Model. It compares them cycle-by-cycle. Any discrepancy immediately triggers a fatal error and halts the simulation, logging the failing vector for debugging in Verdi.

## Coverage Driven Verification (CDV)

How do we know when we are done testing? "When the tests pass" is insufficient. We must prove we tested everything.

### Code Coverage
Automatically collected by the simulator (Synopsys VCS).
*   **Line Coverage:** Has every line of RTL executed?
*   **Toggle Coverage:** Has every bit of every register/wire transitioned 0->1 and 1->0?
*   **Condition/FSM Coverage:** Have all branches of `if/else` and `case` statements been evaluated?

### Functional Coverage (Covergroups)
Written by the verification engineer. It measures whether specific, meaningful *scenarios* have occurred.
For the ALU, we define covergroups to ensure:
*   Every opcode has been executed.
*   Addition has been tested with `A > B`, `A < B`, and `A == B`.
*   Operations resulting in Overflow, Zero, and Negative flags have been heavily exercised.
*   Consecutive back-to-back operations of the same and different types.

## Assertions (SVA)

SystemVerilog Assertions (SVA) are placed directly in the RTL or bound to it. They act as continuous, active monitors of protocol and behavior.
Example: *Ensure that if the reset is asserted, the output is zero on the next clock cycle.*
If an assertion fails during simulation, it immediately flags a protocol violation, drastically reducing debug time compared to tracking a bad value through the datapath to the scoreboard.
