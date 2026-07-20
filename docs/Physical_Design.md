# Physical Design Considerations

## Introduction

Physical Design (PD) is the translation of a logical netlist into a geometric representation. It is a complex optimization problem governed by the constraints of physics and manufacturing capabilities.

## 1. Floorplanning

Floorplanning is the most critical stage. A bad floorplan cannot be fixed by a good router.
*   **Core Area & Utilization:** The total area available for standard cells. A target utilization of 70-75% is standard. Pushing utilization higher (>85%) leads to severe routing congestion and unresolvable DRC errors.
*   **Macro Placement:** (Not applicable for this pure-logic ALU, but critical in full SoCs). SRAMs and hard IPs must be placed strategically along the periphery or clustered to minimize wirelength to interacting logic.
*   **Pin Assignment:** The location of I/O pins significantly affects the placement of internal logic.

## 2. Power Planning (PDN)

The Power Delivery Network (PDN) must supply pristine VDD and VSS to millions of switching transistors.
*   **IR Drop (Voltage Drop):** Wires have resistance. As current ($I$) flows through the metal layers to reach the standard cells, voltage drops ($V = IR$). If the voltage at the cell falls below its specified operating limit, its delay increases exponentially, leading to timing failures. We combat IR drop by creating a robust grid (stripes and rings) using the thickest, uppermost metal layers.
*   **Electromigration (EM):** At high current densities, the electron "wind" physically moves metal atoms, eventually causing opens (broken wires) or shorts. The PDN must be wide enough to keep current densities below foundry limits for a given lifespan (e.g., 10 years).

## 3. Placement and Congestion

The Placer (ICC2) attempts to minimize Total Wire Length (TWL) while preventing congestion.
*   **Congestion:** Occurs when the number of routing tracks required in a specific area exceeds the number of tracks available on the metal layers. This is visualized as a "heatmap." Severe congestion prevents the router from completing, resulting in unrouted nets.
*   **Cell Density:** The placer must avoid clumping too many highly active cells together to prevent localized thermal hotspots and severe dynamic IR drop.

## 4. Clock Tree Synthesis (CTS) Impacts

The Clock Tree is the largest, most active, and most power-hungry net in the design.
*   **Oversizing:** Using excessively large buffers to minimize skew wastes massive amounts of dynamic power ($P = \alpha C V^2 f$).
*   **Shielding:** In advanced nodes, critical clock nets are often shielded by adjacent VSS wires to prevent crosstalk-induced jitter.

## 5. DFM (Design for Manufacturability)

As we approach the limits of optical lithography, the shapes drawn in GDSII are not exactly what prints on the wafer.
*   **Antenna Effects:** During plasma etching, long, floating metal wires accumulate charge. If connected to a transistor gate, this charge can destroy the thin gate oxide. PD tools automatically insert "antenna diodes" to bleed off this charge during manufacturing.
*   **Metal Fill:** To ensure uniform planarization (CMP) between metal layers, empty spaces must be filled with dummy metal polygons. This alters the capacitance of nearby signal nets and must be accounted for in final parasitic extraction.
