# ISA Specification v1.0 (Fixed 4-bit Opcode Revision)

This document defines the Instruction Set Architecture (ISA) v1.0 for the custom 8-bit multi-cycle microprocessor, utilizing a fixed 4-bit opcode layout.

---

## 1. CPU Specifications

| Feature | Specification |
| :--- | :--- |
| **Data Path Width** | 8-bit |
| **Instruction Width** | 16-bit |
| **Address Space** | 8-bit (Harvard Architecture) |
| **Instruction Memory** | 256 words (16-bit word-addressable, 8-bit PC) |
| **Data Memory** | 256 bytes (8-bit byte-addressable, 8-bit address) |
| **Registers** | 8 general-purpose registers (R0-R7), 8-bit wide |
| **Execution Model** | Multi-cycle FSM (Fetch $\rightarrow$ Decode $\rightarrow$ Execute $\rightarrow$ Memory $\rightarrow$ Writeback) |

---

## 2. Register Map

The CPU features 8 general-purpose registers (GPRs), R0 through R7.

* **Register Address Range**: `3'b000` (R0) to `3'b111` (R7)
* **Reset State**: All registers are synchronously initialized to `8'h00` when `rst` is asserted.
* **R0 Behavior**: R0 acts as a normal read/write general-purpose register.

---

## 3. Instruction Formats (Fixed 4-Bit Opcode)

Every instruction features a fixed 4-bit Opcode in bits `[15:12]`. This simplifies the control unit by allowing it to decode all instructions using a single, uniform opcode slice.

### 3.1 Register-Register Format (R-type)
Used for arithmetic, logical, and move operations between registers.

```
 15      12 11    9 8     6 5     3 2     0
+----------+-------+-------+-------+-------+
|  Opcode  |  Rd   |  Rs1  |  Rs2  |Unused |
+----------+-------+-------+-------+-------+
```
* **Opcode [15:12]**: 4-bit instruction identifier.
* **Rd [11:9]**: 3-bit Destination Register address.
* **Rs1 [8:6]**: 3-bit Source Register 1 address.
* **Rs2 [5:3]**: 3-bit Source Register 2 address.
* **Unused [2:0]**: 3-bit padding (defaults to `3'b000`).

### 3.2 Immediate / Direct Memory Format (I-type)
Used for loading constants, direct memory loads, and direct memory stores.

```
 15      12 11    9 8 7                   0
+----------+-------+-+---------------------+
|  Opcode  | Rd/Rs |U|     Immediate8      |
+----------+-------+-+---------------------+
```
* **Opcode [15:12]**: 4-bit instruction identifier.
* **Rd/Rs [11:9]**: 3-bit Register address (Destination `Rd` for LDI/LD, Source `Rs` for ST).
* **U [8]**: 1-bit Unused (defaults to `1'b0`).
* **Immediate8 [7:0]**: 8-bit immediate value or direct data memory address.

### 3.3 Register Indirect Memory Format (M-type)
Used for memory loads and stores where the memory address is stored in a register.

```
 15      12 11    9 8     6 5             0
+----------+-------+-------+---------------+
|  Opcode  | Rd/Rs |  Rs1  |    Unused     |
+----------+-------+-------+---------------+
```
* **Opcode [15:12]**: 4-bit instruction identifier.
* **Rd/Rs [11:9]**: 3-bit Register address (Destination `Rd` for LDR, Source `Rs` for STR).
* **Rs1 [8:6]**: 3-bit Base Address Register. (Aligned with R-type Rs1 for multiplexer optimization).
* **Unused [5:0]**: 6-bit padding (defaults to `6'b000000`).

### 3.4 Control Flow Format - Jump (J-type)
Used for unconditional jumps to a target address.

```
 15      12 11    8 7                     0
+----------+-------+-----------------------+
|  Opcode  |Unused |     Target Addr8      |
+----------+-------+-----------------------+
```
* **Opcode [15:12]**: 4-bit instruction identifier.
* **Unused [11:8]**: 4-bit padding (defaults to `4'h0`).
* **Target Addr8 [7:0]**: 8-bit instruction memory target address.

### 3.5 Control Flow Format - Branch (B-type)
Used for conditional branches.

```
 15      12 11    9 8 7                   0
+----------+-------+-+---------------------+
|  Opcode  | Cond  |U|     Target Addr8      |
+----------+-------+-+---------------------+
```
* **Opcode [15:12]**: 4-bit instruction identifier.
* **Cond [11:9]**: 3-bit Branch Condition field.
* **U [8]**: 1-bit Unused.
* **Target Addr8 [7:0]**: 8-bit instruction memory target address.

---

## 4. Instruction Set Encoding

We allocate the 4-bit opcode space (`0000` to `1101` for the 14 defined instructions).

| Mnemonic | Format | Opcode [15:12] | Description | Action |
| :--- | :---: | :---: | :--- | :--- |
| **NOP** | - | `4'b0000` | No Operation | No state change |
| **ADD** | R-type | `4'b0001` | Register Addition | `Rd = Rs1 + Rs2` (updates flags) |
| **SUB** | R-type | `4'b0010` | Register Subtraction | `Rd = Rs1 - Rs2` (updates flags) |
| **AND** | R-type | `4'b0011` | Register Logical AND | `Rd = Rs1 & Rs2` (updates flags) |
| **OR** | R-type | `4'b0100` | Register Logical OR | `Rd = Rs1 \| Rs2` (updates flags) |
| **XOR** | R-type | `4'b0101` | Register Logical XOR | `Rd = Rs1 ^ Rs2` (updates flags) |
| **MOV** | R-type | `4'b0110` | Register Move | `Rd = Rs1` (Rs2 is unused) |
| **LDI** | I-type | `4'b0111` | Load Immediate | `Rd = Imm8` |
| **LD** | I-type | `4'b1000` | Direct Memory Load | `Rd = DataMem[Addr8]` |
| **ST** | I-type | `4'b1001` | Direct Memory Store | `DataMem[Addr8] = Rs` |
| **LDR** | M-type | `4'b1010` | Register-Indirect Load | `Rd = DataMem[Rs1]` |
| **STR** | M-type | `4'b1011` | Register-Indirect Store | `DataMem[Rs1] = Rs` |
| **JMP** | J-type | `4'b1100` | Unconditional Jump | `PC = Addr8` |
| **BR** | B-type | `4'b1101` | Conditional Branch | If Cond met, `PC = Addr8` |

### 4.1 Branch Conditions (`Cond` Field [11:9])

For the `BR` instruction (opcode `4'b1101`), the `Cond` field `[11:9]` dictates the branch evaluation:

| Condition Code `[11:9]` | Mnemonic | Name | Condition Evaluation |
| :---: | :---: | :--- | :--- |
| `3'b000` | **BZ** | Branch if Zero | `Status[0] == 1` |
| `3'b001` | **BNZ** | Branch if Not Zero | `Status[0] == 0` |
| `3'b010` | **BC** | Branch if Carry | `Status[1] == 1` |
| `3'b011` | **BB** | Branch if Borrow | `Status[2] == 1` |

---

## 5. Status Register Definition

The CPU status register is an 8-bit register updated by the Control Unit after execution of any ALU operations (`ADD`, `SUB`, `AND`, `OR`, `XOR`).

```
 7          3   2     1     0
+------------+-----+-----+-----+
|  Reserved  |  B  |  C  |  Z  |
+------------+-----+-----+-----+
```

* **Bit 0 (Z - Zero Flag)**: Asserted when the ALU result is `8'h00`.
* **Bit 1 (C - Carry Flag)**: Asserted when an addition overflows the 8-bit unsigned range (valid only after `ADD`).
* **Bit 2 (B - Borrow Flag)**: Asserted when a subtraction requires a borrow (valid only after `SUB`).
* **Bits [7:3] (Reserved)**: Reserved. Read as `0`.
