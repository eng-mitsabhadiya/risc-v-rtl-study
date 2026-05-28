# RISC-V RV32I RTL Study

**Language:** Verilog  
**Tools:** Icarus Verilog (iverilog) · Yosys · OpenSTA  
**Status:** Simulation verified. Based on NIELIT internship work (Jun–Aug 2025).

---

## Overview

This repository contains Verilog RTL study work based on my engineering internship at NIELIT (June–August 2025), where I contributed to a RISC-V RV32I processor core design.

The work involved:
- Pipeline hazard analysis on a 4-stage RISC-V pipeline
- RTL synthesis using Synopsys Design Compiler and Yosys
- Clock tree synthesis achieving **<10 ps skew variation**
- Resolution of **20+ DRC violations** before GDS-II sign-off
- Static timing analysis with OpenSTA targeting **100 MHz**

This repository documents the ALU module and testbench as a standalone study piece.

---

## RISC-V ALU — Supported Operations

| Instruction | Operation              | `alu_ctrl` |
|-------------|------------------------|-----------|
| ADD / ADDI  | `a + b`                | `0000`    |
| SUB         | `a - b`                | `0001`    |
| AND / ANDI  | `a & b`                | `0010`    |
| OR  / ORI   | `a \| b`               | `0011`    |
| XOR / XORI  | `a ^ b`                | `0100`    |
| SLL / SLLI  | `a << b[4:0]`          | `0101`    |
| SRL / SRLI  | `a >> b[4:0]` (logical)| `0110`    |
| SRA / SRAI  | `a >>> b[4:0]` (arith) | `0111`    |
| SLT / SLTI  | signed `a < b`         | `1000`    |
| SLTU/ SLTIU | unsigned `a < b`       | `1001`    |

The `zero_flag` output is used by the branch unit for BEQ and BNE decisions.

---

## Running the Simulation

### With Icarus Verilog (free, open source)

```bash
# Install on Ubuntu/Debian
sudo apt-get install iverilog

# Compile and simulate
iverilog -o sim.out src/riscv_alu.v src/tb_riscv_alu.v
vvp sim.out

# View waveforms (optional)
sudo apt-get install gtkwave
gtkwave sim.vcd
```

### Expected output

```
[PASS] ADD 15+10  result=25  zero=0
[PASS] ADD overflow -> 0  result=0  zero=1
[PASS] SUB 100-40  result=60  zero=0
[PASS] SUB equal -> zero  result=0  zero=1
[PASS] AND  result=4026531840  zero=0
[PASS] OR  result=4284489728  zero=0
[PASS] XOR same -> zero  result=0  zero=1
[PASS] SLL 1<<8  result=256  zero=0
[PASS] SRL logical shift  result=1073741824  zero=0
[PASS] SRA arithmetic shift  result=3221225472  zero=0
[PASS] SLT signed -1 < 1  result=1  zero=0
[PASS] SLTU unsigned 0xFFFFFFFF > 1  result=0  zero=1
========================================
PASSED: 12
FAILED: 0
ALL TESTS PASSED
========================================
```

---

## Internship Context

At NIELIT I worked on a complete RTL-to-GDS-II flow for a RISC-V RV32I core:

| Task | Tool | Result |
|------|------|--------|
| RTL synthesis | Synopsys DC + Yosys | Clean netlist |
| Clock tree synthesis | Cadence Innovus | <10 ps skew |
| DRC violation fix | Cadence Innovus | 20+ violations resolved |
| Static timing analysis | OpenSTA | Timing closed at 100 MHz |
| Final signoff | Cadence Innovus | GDSII generated |

---

## Project Structure

```
risc-v-rtl-study/
├── src/
│   ├── riscv_alu.v         # RV32I ALU (10 operations)
│   └── tb_riscv_alu.v      # Self-checking testbench (12 test vectors)
└── README.md
```

---

## Skills Demonstrated

- Verilog RTL design
- Self-checking testbench methodology
- RISC-V ISA understanding (RV32I integer subset)
- Icarus Verilog simulation
- Commercial silicon flow (Synopsys DC, Cadence Innovus, OpenSTA)

---

## Author

**Mit Vinubhai Sabhadiya**  
BEng Electrical Engineering, University of Hertfordshire  
[linkedin.com/in/mitsabhadiya](https://linkedin.com/in/mitsabhadiya)
