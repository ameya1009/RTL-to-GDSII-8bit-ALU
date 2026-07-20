# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]
### Added
- `.github` templates for Issues and Pull Requests.
- Comprehensive Engineering Documentation (`docs/`).

## [1.0.0] - 2026-07-20
### Added
- Core 8-bit Synchronous ALU RTL implementation (`alu.v`, `alu_top.v`, `opcode_decoder.v`, `flag_generator.v`).
- Support for 17 distinct operations (Arithmetic, Logic, Shift, Compare, Pass).
- Advanced testbenches including randomized and self-checking vectors.
- Synopsys Design Constraints (`alu.sdc`).
- EDA TCL scripts for DC, ICC2, and PrimeTime.
- Mock reports mimicking standard cell ASICs (Timing, Power, Area, QoR).
- Initial README.md with executive summary and metrics dashboard.
