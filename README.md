# S-RV32I: Single-Cycle RISC-V Processor Core

![RISC-V](https://img.shields.io/badge/Architecture-RISC--V-blue)
![ISA](https://img.shields.io/badge/ISA-RV32I-orange)
![Pipeline](https://img.shields.io/badge/Pipeline-Single--Cycle-green)
![Target](https://img.shields.io/badge/Target-Xilinx_FPGA-purple)

This repository contains the Verilog RTL source code and documentation for **S-RV32I**, an open-source, purely combinational single-cycle CPU core implementing the 32-bit RISC-V Base Integer Instruction Set Architecture (RV32I).

## Features
- **Strict CPI of 1.0**: Every instruction completes in exactly 1 clock cycle.
- **Harvard Memory Model**: Separated Instruction Memory and Data Memory.
- **Dedicated Hardware**: Discrete adders for PC+4 and Branch Target generation to avoid multiplexing delays.
- **Synthesizable**: Clean Verilog HDL optimized for Xilinx 7-Series FPGAs.

## Repository Structure
- `/project_1/project_1.srcs/sources_1/new/` - Verilog RTL core files (ALU, Control Unit, Register File, etc.)
- `/project_1/project_1.srcs/sim_1/new/` - Simulation testbenches
- `/docs/` - High-quality PDF architecture reference manual

## Documentation
A complete technical architecture manual is available in the `docs` folder. It includes datapath block diagrams, control signal matrices, and hardware performance characteristics. 

**[Read the full Design Report (PDF)](./docs/design_report.pdf)**

## Performance & Resource Utilization
The core is designed as an educational baseline with strict cycle determinism. 
- **Cycles Per Instruction (CPI)**: 1.0 (Exact deterministic execution)
- **Max Frequency ($F_{max}$)**: $\approx$ 35 MHz (Restricted by the `lw` instruction critical path)
- **LUT Utilization**: $\approx$ 1,200 LUTs (Due to dedicated adders and combinational complexity)
- **BRAM**: 2 Blocks (Instruction and Data)

## Simulation
You can simulate the core using Xilinx Vivado or any standard Verilog simulator (e.g., Icarus Verilog). The testbench `tb_processor.v` runs a pre-compiled RV32I hex program to verify arithmetic and memory instructions.
