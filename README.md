# RISC-V 单周期处理器实现

## 概述
本项目是 RISC-V 架构的单周期实现。RISC-V 是一种基于精简指令集计算（RISC）原则的开源指令集架构（ISA）。本设计经过扩展，支持多种指令类型，以保证功能的完整性和良好的性能。该实现的目标是提供一个清晰、高效、直接的设计，适合教学使用，也适合希望理解 RISC-V 架构核心概念的人。

## 项目结构
- **RTL_Code/**：RISC-V 单周期处理器的 Verilog 源代码（PC、指令存储器、寄存器堆、ALU、控制单元、数据存储器、多路选择器和顶层模块）。
- **Assembly/Assembly.asm**：用于验证处理器功能的汇编代码。
- **Schematics/**：处理器设计的原理图，包括扩展后的版本。
- **Simulations/**：测试平台 `RISC_V_tb.v`。
- **Data/**：指令存储器、寄存器堆和数据存储器的初始化文件。
- **DO_File/**：ModelSim/Questa 的 DO 脚本，可用于加快仿真。
- **Constraint_File/**：Basys3 开发板的 XDC 约束文件。

## 原理图
### RISC-V 单周期处理器基本原理图
![基本原理图](Schematics/Single_Cycle_Processor.png)

### 加入 J 型指令后的扩展原理图
![扩展原理图](Schematics/Enhanced_datapath_(J-type).png)

## 控制单元原理
![控制单元](Schematics/Final_Control_Unit_Schematic.png)
### ALU 译码器真值表

| ALUOp | funct3 | {op5, funct7[5]} | ALUControl | 指令 |
|-------|--------|------------------|------------|-------------|
| 00    |   x    |        x         | 000（加）  | lw, sw      |
| 01    |   x    |        x         | 001（减） | beq      |
| 10    | 000    | 00, 01, 10       | 000（加）  | add         |
| 10    | 000    | 11               | 001（减） | sub     |
| 10    | 010    |        x         | 101（小于则置位） | slt |
| 10    | 110    |        x         | 011（或）   | or          |
| 10    | 111    |        x         | 010（与）  | and         |

### 立即数处理表

| ImmSrc | ImmExt | 类型 | 说明                |
|--------|--------|------|----------------------------|
| 00     | {{20{Instr[31]}}, Instr[31:20]} | I  | 12 位有符号立即数 |
| 01     | {{20{Instr[31]}}, Instr[31:25], Instr[11:7]} | S | 12 位有符号立即数 |
| 10     | {{20{Instr[31]}}, Instr[7], Instr[30:25], Instr[11:8], 1'b0} | B | 13 位有符号立即数 |
| 11     | {{12{Instr[31]}}, Instr[19:12], Instr[20], Instr[30:21], 1'b0} | J | 21 位有符号立即数 |

### 主译码器真值表

| 指令 | Opcode   | RegWrite | ImmSrc | ALUSrc | MemWrite | ResultSrc | Branch | ALUOp | Jump |
|-------------|----------|----------|--------|--------|----------|-----------|--------|-------|------|
| lw          | 0000011  | 1        | 00     | 1      | 0        | 01        | 0      | 00    | 0    |
| sw          | 0100011  | 0        | 01     | 1      | 1        | xx        | 0      | 00    | 0    |
| R 型指令          | 0110011  | 1        | xx     | 0      | 0        | 00        | 0      | 10    | 0    |
| beq         | 1100011  | 0        | 10     | 0      | 0        | xx        | 1      | 01    | 0    |
| I 型 ALU 指令  | 0010011  | 1        | 00     | 1      | 0        | 00        | 0      | 10    | 0    |
| jal         | 1101111  | 1        | 11     | x      | 0        | 10        | 0      | xx    | 1    |

## 使用方法

1. **进入项目目录**：
   后续可按需用 `git init` 初始化你自己的仓库并关联远程地址。
2. **打开工程**：
   用你习惯的 Verilog 开发环境（例如 Vivado）打开工程。
3. **运行仿真**：
   使用提供的 DO 文件（`DO_File/RISC_V.do`）建立并运行仿真，以提高仿真速度。
4. **分析结果**：
   对照 `Schematics/` 中的原理图或自行观察仿真波形，验证处理器工作是否正确。
5. **修改并实验**：
   可以自由修改 Verilog 源文件或汇编代码（`Assembly/Assembly.asm`），测试不同场景，加深对 RISC-V 架构的理解。

## 参考资料

本项目参考了 Sarah L. Harris 和 David Harris 的《Digital [Design and Computer Architecture RISC-V Edition](https://www.amazon.com/Digital-Design-Computer-Architecture-RISC-V/dp/0128200642)》一书，该书是本实现中架构与设计原理的主要依据。
