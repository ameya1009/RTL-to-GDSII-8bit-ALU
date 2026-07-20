# Engineering Challenges and Trade-offs

## The Iron Triangle of ASIC Design: PPA

Every decision in ASIC architecture and implementation is a compromise between **Power, Performance (Timing), and Area (PPA)**. You cannot optimize one without degrading at least one of the others.

### 1. Leakage Power vs. Setup Time

In deep submicron nodes (<= 28nm), static leakage power (subthreshold leakage) becomes a dominant concern, sometimes exceeding dynamic switching power.
*   **The Problem:** To fix setup time violations on critical paths, tools will automatically swap standard $V_t$ (SVT) cells for Low $V_t$ (LVT) cells. LVT cells switch significantly faster, but they leak exponentially more current even when inactive.
*   **The Trade-off:** We must meticulously constrain the use of LVT cells (e.g., setting a `set_max_leakage_power` constraint or limiting LVT usage to 10% of the design). The engineering challenge is closing timing on the ALU's arithmetic paths without relying entirely on leaky, fast cells, forcing the synthesis tool to find better logic restructuring solutions.

### 2. Area vs. Routing Congestion

It is tempting to aim for 90% core utilization to minimize silicon area and unit cost.
*   **The Problem:** High utilization packs standard cells densely. When the router attempts to connect them, it runs out of routing tracks (metal layer resources). This leads to DRC violations, shorts, and unroutable nets. To fix it, the router takes inefficient detours, drastically increasing wire capacitance, which destroys timing and increases power.
*   **The Trade-off:** A lower utilization (e.g., 65-70%) increases die size (and cost) but allows the router to complete cleanly, often resulting in better post-route timing and lower power due to shorter, straighter wire paths.

### 3. Pipeline Depth vs. Latency

If our 8-bit ALU fails to meet a very aggressive frequency target (e.g., 2 GHz), the architectural solution is pipelining—inserting register stages within the arithmetic logic.
*   **The Problem:** Pipelining increases throughput (higher frequency) but increases latency (number of clock cycles to get a result). In a CPU, ALU latency directly impacts Branch Misprediction Penalties and requires complex data forwarding networks to avoid pipeline stalls. Furthermore, pipelining adds area (the registers) and power (the clock tree driving those registers).
*   **The Trade-off:** For this project, we maintained a single-cycle latency architecture, accepting a lower maximum frequency to keep the system-level integration simple and the area footprint minimal.

### 4. Over-designing for the Worst Case

Static Timing Analysis guarantees operation under the absolute worst-case PVT corner (e.g., lowest voltage, highest temperature, slowest silicon).
*   **The Problem:** This worst-case scenario might statistically occur in less than 0.1% of manufactured chips. Over-optimizing the design to pass this corner forces the tools to use large, power-hungry cells.
*   **The Reality:** Modern flows use Statistical Static Timing Analysis (SSTA) or Parametric OCV to avoid extreme pessimism. The challenge is setting appropriate derating margins—being safe enough to guarantee yield without needlessly inflating power and area.
