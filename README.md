# 32-bit Single-Cycle RISC-V Processor (Verilog)

A complete **RV32I single-cycle CPU** written in Verilog, with a self-checking testbench for every module
and an end-to-end test program that sums an array in memory.

Built as the Complex Engineering Activity (CEA) for the **Digital System Design Lab (CEL-442)**,
BS Computer Engineering, Bahria University Islamabad.

![CPU overview](docs/images/cpu_final.png)

## Supported instructions

| Type | Instructions |
|---|---|
| R-type | `add` `sub` `and` `or` `xor` `sll` `srl` `sra` `slt` `sltu` |
| I-type ALU | `addi` `andi` `ori` `xori` `slli` `srli` `srai` `slti` `sltiu` |
| Load / Store | `lw` `sw` |
| Branch | `beq` `bne` |

## Datapath

```
PC ──► Instruction Memory ──► Control Unit ──► ALU Control
 │            │                     │               │
 │            ▼                     ▼               ▼
 │      Register File ──► MUX (ALUSrc) ──────────► ALU ──► Data Memory ──► MUX (MemtoReg) ──► Register File
 │            ▲                                     │
 │       Immediate Gen ─────────────────────────────┘
 └──► PC + 4 / Branch Adder ──► MUX (PCSrc) ──► PC
```

The full block diagram is in [`docs/images/block_diagram.pdf`](docs/images/block_diagram.pdf).

## Repository layout

```
rtl/                     Synthesizable design
├── riscv_single_cycle.v   Top level: wires the datapath together
├── program_counter.v      PC register
├── instruction_memory.v   ROM loaded from program.mem ($readmemh)
├── control_unit.v         Main decoder (opcode → control signals)
├── alu_control.v          ALUOp + funct3/funct7 → ALU operation
├── alu.v                  10-operation 32-bit ALU with zero flag
├── register_file.v        32 × 32-bit registers, x0 hard-wired to 0
├── imm_gen.v              I / S / B immediate generator
├── data_memory.v          Word-addressed data RAM
├── adder.v, mux2.v        Building blocks
└── program.mem            Test program (array sum) in hex
testbench/               One self-checking testbench per module + full-CPU test
docs/                    Report (PDF) and figures
```

## Verification

Every module has its own testbench that prints `PASS` / `FAIL` per check. The full-CPU testbench runs
`program.mem`, which stores the array `{25, 12, 48, 7, 31}` in data memory, loops over it with `lw`/`add`/`beq`
and checks that the sum **123** ends up in `x7`.

| Testbench | Checks |
|---|---|
| tb_adder | 6 |
| tb_alu | 12 |
| tb_alu_control | 16 |
| tb_control_unit | 7 |
| tb_data_memory | 6 |
| tb_imm_gen | 11 |
| tb_instruction_memory | 24 |
| tb_mux2 | 7 |
| tb_program_counter | 9 |
| tb_register_file | 7 |
| tb_riscv_single_cycle (full CPU) | 14 |

All **119 checks pass** with Icarus Verilog.

## Run the simulation

**Icarus Verilog**

```bash
cd rtl
iverilog -g2012 -o cpu ../testbench/tb_riscv_single_cycle.v *.v
vvp cpu
```

Expected tail of the output:

```
PASS t2 (x7) = 123
PASS PC parked at done (0x00000054)
Sum of array (t2 / x7) = 123
tb_riscv_single_cycle: ALL TESTS PASSED
```

**Vivado:** add `rtl/*.v` as design sources, the testbench as a simulation source, and copy `program.mem`
into the simulation directory (or set `MEM_FILE` to its full path).

## Documentation

- [`docs/report.pdf`](docs/report.pdf): design, control-signal tables, waveforms and results.
- [`docs/images/wave_alu.png`](docs/images/wave_alu.png): sample ALU waveform.
