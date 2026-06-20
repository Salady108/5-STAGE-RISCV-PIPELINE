# RISC-V 5-Stage Pipelined CPU (Verilog)

A modular RV32I-subset CPU implementation in Verilog with a classic 5-stage pipeline:

- IF: Instruction Fetch
- ID: Instruction Decode / Register Read
- EX: Execute / ALU
- MEM: Data Memory / Branch Resolution
- WB: Write Back

This project includes hazard handling (forwarding + load-use stalling), branch/jump control, a simulation testbench, and waveform generation for debugging.

## Team Members

- Shresh Parti
- VamshiKrishna
- Sriprahlad

## Repository Overview

### Top-Level and Simulation

- `PipelineCPU.v` - Top-level CPU integrating all stages and control paths
- `tb_riscv_sc.v` - Testbench (clock/reset stimulus, monitor, VCD dump)
- `Makefile` - Build, simulate, waveform, cleanup targets

### Core Datapath Modules

- `PC.v` - Program counter with enable (stall support)
- `InstructionMemory.v` - 128-byte instruction memory loaded from `TEST_INSTRUCTIONS.dat`
- `Register.v` - 32x32 register file (x0 hardwired to 0, x2 initialized to 128)
- `ImmGen.v` - Immediate generator for I/S/B/J types (plus shift-immediate handling)
- `ALU.v` - ALU operations (ADD/SUB/AND/OR/XOR/SLL/SRL/SRA/SLT/SLTU)
- `DataMemory.v` - 128-byte byte-addressed data memory

### Control and Decision Logic

- `Control.v` - Main control decoder from opcode
- `ALUCtrl.v` - ALU control decoder from ALUOp + funct fields
- `BranchControl.v` - Branch/jump PC select logic

### Hazard and Forwarding

- `hazard_detection_unit.v` - Load-use hazard detection + forwarding control
- `forwarding_mux.v` - Source selection for forwarded ALU operands

### Pipeline Registers

- `IF_IDRegister.v` - IF/ID pipeline latch
- `ID_EXRegister.v` - ID/EX pipeline latch (+ flush support)
- `EX_MEMRegister.v` - EX/MEM pipeline latch
- `MEM_WBRegister.v` - MEM/WB pipeline latch

### Utility/Helper Blocks

- `Adder.v` - 32-bit adder
- `Mux2to1.v` - 2:1 mux
- `Mux3to1.v` - 3:1 mux
- `ShiftLeftOne.v` - Left-shift by 1 (branch/jump offset prep)

### Program/Input/Artifacts

- `TEST_INSTRUCTIONS.dat` - Instruction bytes loaded into instruction memory
- `sim` - Compiled simulation executable (generated)
- `dmp.vcd`, `dump.vcd` - Waveform dumps
- `final_registers.txt` - Saved final register snapshot
- `final_memory.txt` - Saved final memory snapshot

## Pipeline Architecture (High Level)

```mermaid
flowchart LR
    IF[IF: PC + InstructionMemory] --> ID[ID: Control + Register + ImmGen]
    ID --> EX[EX: ALUCtrl + ALU + Forwarding]
    EX --> MEM[MEM: DataMemory + BranchControl]
    MEM --> WB[WB: Writeback Mux + Register Write]

    H[Hazard Detection Unit] --> IF
    H --> ID
    H --> EX
```

## Supported Instruction Classes

Current decode/ALU behavior supports an RV32I subset including:

- R-type ALU ops: add, sub, and, or, xor, sll, srl, sra, slt, sltu
- I-type ALU ops: addi, andi, ori, xori, slti, sltiu, shift-immediates
- Memory: lw, sw
- Control flow: beq, bne, blt, bge, jal, jalr

## Hazard Handling

- Data forwarding from EX/MEM and MEM/WB into EX operands
- Load-use hazard detection with 1-cycle stall (bubble via ID/EX flush)
- IF/ID and PC hold through enable control during stalls

## Build and Run

Prerequisites:

- Icarus Verilog (`iverilog`, `vvp`)
- GTKWave (optional, for waveform viewing)

Commands:

```bash
make compile   # Build sim executable
make sim       # Compile + run simulation
make wave      # Open generated .vcd in GTKWave
make clean     # Remove sim and .vcd files
```

## Reset / Startup Behavior

- Testbench drives `start = 0` initially, then `start = 1`
- Most modules treat reset as active-low (`~start` behavior)
- PC resets to 0
- Register file resets all registers and sets x2 to 128
- Data memory initializes location 0 with value 10 and zeros elsewhere

## Verification Notes

- Use `$monitor` output from testbench to track key registers and memory
- Inspect `dmp.vcd` in GTKWave for stage-by-stage behavior
- Compare end state against:
  - `final_registers.txt`
  - `final_memory.txt`

## Limitations / Scope

- Fixed-size memories (128 bytes each for instruction/data arrays)
- Educational pipeline model (no caches, exceptions, or interrupts)
- Branch resolution path is simple and intended for clarity over performance

## Typical Workflow

1. Update or replace program bytes in `TEST_INSTRUCTIONS.dat`
2. Run simulation with `make sim`
3. Observe terminal monitor and/or waveform (`make wave`)
4. Validate final architectural state using saved snapshots
