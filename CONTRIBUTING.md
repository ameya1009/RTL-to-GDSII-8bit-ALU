# Contributing to the 8-bit Synchronous ALU Project

First off, thank you for considering contributing to this repository. It's people like you that make open-source hardware a great community!

## Engineering Standards

This repository is maintained at the level of a top-tier ASIC design team. All contributions must adhere to the following standards:

1. **RTL Guidelines:** All Verilog/SystemVerilog must be synthesizable, properly parameterized, and use strictly synchronous design paradigms (except for intended combinational datapaths). No latches are permitted unless explicitly documented and required.
2. **Verification:** Any new feature MUST be accompanied by updates to `self_checking_tb.v`. Random stimulus and corner cases must pass 100% before a PR is accepted.
3. **Documentation:** Updates to the datapath or features require corresponding updates to `docs/Architecture.md` and relevant Mermaid diagrams.
4. **Linting:** Ensure your code passes standard HDL linting (e.g., Verilator lint or SpyGlass) without warnings.

## Pull Request Process

1. Fork the repo and create your branch from `main`.
2. Ensure your changes simulate correctly in Synopsys VCS or an equivalent IEEE 1364 simulator.
3. Update the `CHANGELOG.md`.
4. Issue a Pull Request utilizing the provided `PULL_REQUEST_TEMPLATE.md`.
5. A maintainer will perform a strict code review mimicking industry tape-out checks.
