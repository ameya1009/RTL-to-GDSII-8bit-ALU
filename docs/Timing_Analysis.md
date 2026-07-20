# Static Timing Analysis (STA)

## Fundamentals

Static Timing Analysis is the exhaustive, mathematical validation that all timing constraints in a digital design are met under all operational conditions, without requiring logic simulation. It is the definitive signoff metric for performance. The core tenets are Setup Time and Hold Time.

### Setup Time
The minimum amount of time the data must be stable *before* the active edge of the clock. A setup violation implies the data is arriving too late to be reliably captured.
**Resolution:** Decrease combinational delay, decrease clock frequency, or use lower-$V_t$ (faster, leakier) cells.

$$T_{clk\_period} \ge T_{clk-to-Q} + T_{logic\_delay} + T_{setup} + T_{skew}$$

### Hold Time
The minimum amount of time the data must remain stable *after* the active edge of the clock. A hold violation implies the data is changing too fast, potentially overwriting the previous value in the receiving flop. Hold time is independent of clock frequency.
**Resolution:** Add delay (buffers) to the data path.

$$T_{clk-to-Q} + T_{logic\_delay} \ge T_{hold} + T_{skew}$$

## The Role of the Clock Tree

Prior to Clock Tree Synthesis (CTS), clocks are considered "ideal"—they arrive at all flops simultaneously ($T_{skew} = 0$). Post-CTS, the physical reality of buffers and wire resistance/capacitance introduces insertion delay and skew.

*   **Insertion Delay (Latency):** The time it takes for the clock to travel from the root pin to a flop.
*   **Skew:** The difference in clock arrival times between two communicating flops.

Positive skew (clock arrives at the destination flop later than the source flop) helps setup time but hurts hold time. Negative skew hurts setup time but helps hold time.

## Multi-Corner Multi-Mode (MCMM) Analysis

Silicon behavior varies drastically across Process (P), Voltage (V), and Temperature (T) variations—collectively known as PVT corners. STA must be performed across multiple corners to guarantee yield.

1.  **Worst-Case (Setup Signoff):** Slow Process, Low Voltage, High Temperature (SS, 0.9V, 125C). Cell delays are maximized, exposing setup violations.
2.  **Best-Case (Hold Signoff):** Fast Process, High Voltage, Low Temperature (FF, 1.1V, -40C). Cell delays are minimized, exposing hold violations.

## On-Chip Variation (OCV)

Even within the same die, variations exist due to local process fluctuations and IR drop. PrimeTime uses Advanced OCV (AOCV) or Parametric OCV (POCV) to apply statistical derating factors to delays. For example, when checking setup, the tool might artificially speed up the clock path to the destination flop while slowing down the data path, ensuring robustness against local variations.

## ALU Specific Timing

In our 8-bit ALU, the critical path for setup time will almost certainly be the arithmetic operations (ADD/SUB). The path originates at the `operand_a`/`operand_b` registers, traverses the Ripple Carry Adder, passes through the output selection multiplexer, and terminates at the `result` register.

If PrimeTime reports a setup violation here during signoff, the typical physical design solution is to size up the gates within the adder or swap them for LVT (Low Threshold Voltage) variants, paying a penalty in leakage power to achieve timing closure.
