# The RTL-to-GDSII Flow

## Introduction

The transformation of an abstract Register Transfer Level (RTL) description into a physical Geometric Data Stream (GDSII) file represents the core of modern digital ASIC implementation. This document outlines the rigorous, multi-stage methodology employed for the 8-bit Synchronous ALU, reflecting standard industry practices utilizing the Synopsys toolchain.

## The Flow Paradigm

The flow is not strictly linear; it is a highly iterative process governed by the concept of "Convergence." At each stage, metrics for Timing (Performance), Power, and Area (PPA) are evaluated against stringent constraints. Failure to meet these criteria necessitates looping back to earlier stages—from minor ECOs (Engineering Change Orders) to fundamental RTL architectural revisions.

```mermaid
graph TD
    RTL[RTL Design & Verification] --> Synth[Logic Synthesis]
    Synth --> DFT[Design for Test Insertion]
    DFT --> FP[Floorplanning & Power Planning]
    FP --> Place[Placement]
    Place --> CTS[Clock Tree Synthesis]
    CTS --> Route[Routing]
    Route --> Signoff[Signoff & Tapeout]
    
    Signoff -.-> |Timing Violations| Route
    Route -.-> |Congestion| Place
    Place -.-> |Area Issues| Synth
```

## Stage-by-Stage Breakdown

### 1. Logic Synthesis (Synopsys Design Compiler - DC)

*   **Objective:** Translate behavioral/structural RTL (Verilog/SystemVerilog) into a technology-dependent gate-level netlist.
*   **Inputs:** RTL source code, Standard Cell Library (.lib, .db), SDC Constraints (Clocks, I/O delays, max area).
*   **Process:**
    *   **Translation (GTECH):** Parsing RTL into boolean equations and unmapped generic gates.
    *   **Optimization:** Logic minimization, constant propagation, dead code elimination.
    *   **Technology Mapping:** Binding generic gates to specific standard cells from the target library while attempting to satisfy the SDC constraints.
*   **Outputs:** Gate-level netlist (.v), SDC constraints for physical design, initial timing/area/power reports.

### 2. Design for Test (DFT)

*   **Objective:** Insert testability structures to allow for manufacturing defect screening.
*   **Implementation:** Typically involves replacing standard flip-flops with scan-flops and linking them into shift registers (scan chains). While omitted in this basic educational ALU project, it is a non-negotiable requirement for production silicon.

### 3. Physical Design: Floorplanning & Power Planning (Synopsys IC Compiler II - ICC2)

*   **Objective:** Define the physical dimensions of the die, place I/O pins/pads, and create a robust power delivery network (PDN).
*   **Criticality:** A poor floorplan leads to routing congestion; a poor PDN leads to unacceptable IR-drop and electromigration (EM) failure.
*   **Process:** Define core utilization (e.g., 70%), place macro blocks (SRAMs, hard IP - n/a for this ALU), and draw VDD/VSS metal stripes/rings.

### 4. Placement (ICC2)

*   **Objective:** Assign a specific physical location to every standard cell in the netlist.
*   **Process:**
    *   **Global Placement:** Rough positioning to minimize overall wirelength and balance congestion.
    *   **Detailed Placement:** Legalizing cell positions (snapping to grids, avoiding overlap).
    *   **Optimization (Pre-CTS):** High-fanout net synthesis, buffer insertion, and gate sizing to fix setup violations based on estimated RC extraction.

### 5. Clock Tree Synthesis (CTS) (ICC2)

*   **Objective:** Distribute the clock signal from the root pin to every sequential element with minimal skew and insertion delay.
*   **Process:** Inserting a balanced network of clock buffers/inverters (e.g., H-Tree or Fishbone topologies). This is a critical power-consuming network.
*   **Post-CTS Optimization:** Fixing hold time violations, as actual clock arrival times are now known. Hold time is aggressively fixed here by inserting delay buffers on short data paths.

### 6. Routing (ICC2)

*   **Objective:** Physically connect all instances according to the netlist using the available metal layers.
*   **Process:**
    *   **Global Routing:** Assigning nets to general routing regions (GCells).
    *   **Detailed Routing:** Laying down the actual metal shapes and vias, strictly adhering to foundry Design Rules (DRC).
    *   **Post-Route Optimization:** Final timing tweaks based on highly accurate, extracted parasitics (SPEF).

### 7. Signoff

*   **Static Timing Analysis (Synopsys PrimeTime):** The ultimate arbiter of timing closure. Uses worst-case/best-case libraries and rigorous OCV (On-Chip Variation) models to guarantee setup and hold across all PVT corners.
*   **Physical Verification (Synopsys IC Validator / Mentor Calibre):**
    *   **DRC (Design Rule Check):** Ensuring no foundry manufacturing rules are broken (spacing, width, etc.).
    *   **LVS (Layout Versus Schematic):** Proving the final GDSII geometry electrically matches the intended netlist.
*   **GDSII Export:** Generation of the final binary file sent to the mask shop.
