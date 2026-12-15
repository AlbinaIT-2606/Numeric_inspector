# Assignment 1: Numeric Data Inspector

**Author:** AlbinaIT-2606
**Course assignment:** Assembly Basics, Data Representation, and NASM Syntax
**Source file:** `src/numeric_inspector.asm`

---

## A. Project Overview

This assignment is about the first steps in x86-64 assembly programming using NASM (Intel syntax) in the SASM IDE. The goal is to understand how data of different sizes is stored in memory, how it is moved into processor registers, and how the processor performs arithmetic on it.

The **Numeric Data Inspector** is a small program that:

- declares variables of different sizes (byte, word, doubleword, quadword) and a constant;
- loads them from memory into 64-bit registers using `MOV` and `MOVZX`;
- stores the loaded values into separate uninitialized variables in `.bss`;
- performs addition, subtraction, multiplication, unsigned division (quotient and remainder), multiplication by a constant, and one signed addition;
- stores every result in its own memory variable so it can be inspected in the SASM debugger.

---

## B. Environment and Program Structure

### Development environment

- **IDE:** SASM
- **Assembler:** NASM
- **Architecture / mode:** x86-64
- **Syntax:** NASM (Intel)
- **OS:** Windows

### Program sections

| Section | Purpose |
|---|---|
| `section .data` | Variables with initial values (`byte_value`, `word_value`, `dword_value`, `qword_value`, `first_number`, `second_number`, `signed_number`) and text strings for output. |
| `section .bss` | Uninitialized memory reserved with `resq`. It holds copies of the loaded values and all arithmetic results. |
| `section .text` | The executable code. |

### Entry point

`global main` makes the label `main` visible to the linker, and `main:` marks the first instruction that is executed. The line `mov rbp, rsp` is a standard SASM line needed for correct debugging.

### Role of registers and memory

Memory is large but slow, and the processor cannot do arithmetic directly on two memory locations. Registers are small, very fast storage places inside the CPU. The typical pattern in this program is: **load from memory into a register, compute in the register, store the result back to memory.**

---

## C. Data Representation

### Declared data types and sizes

| Variable | Directive | Size | Value (hex) |
|---|---|---|---|
| `byte_value` | `db` | 1 byte (8 bits) | `0x2A` |
| `word_value` | `dw` | 2 bytes (16 bits) | `0x1234` |
| `dword_value` | `dd` | 4 bytes (32 bits) | `0x12345678` |
| `qword_value` | `dq` | 8 bytes (64 bits) | `0x1122334455667788` |
| `first_number` | `dq` | 8 bytes | `125` = `0x7D` |
| `second_number` | `dq` | 8 bytes | `8` = `0x08` |
| `signed_number` | `dq` | 8 bytes | `-37` = `0xFFFFFFFFFFFFFFDB` |

`db`, `dw`, `dd`, `dq` differ only in how many bytes they reserve for each value: 1, 2, 4 and 8 bytes. A bigger size allows storing bigger numbers.

**Variable vs constant.** A variable (such as `first_number dq 125`) occupies memory and its value can be changed while the program runs. A constant (`MULTIPLIER equ 3`) occupies no memory: the assembler just replaces the name `MULTIPLIER` with `3` everywhere before the program is created.

### Binary and hexadecimal representation

| Value | Decimal | Binary | Hexadecimal |
|---|---|---|---|
| `byte_value` | 42 | `0010 1010` | `0x2A` |
| `word_value` | 4660 | `0001 0010 0011 0100` | `0x1234` |
| `first_number` | 125 | `0111 1101` | `0x7D` |
| `second_number` | 8 | `0000 1000` | `0x08` |

### Signed integer representation (two's complement)

Signed integers use two's complement. To get the negative of a number: write the positive number in binary, invert all bits, then add 1.

Example for `-37` (shown in 8 bits):

1. `37` = `0010 0101`
2. invert: `1101 1010`
3. add 1: `1101 1011` = `0xDB`

In 64 bits the same value is `0xFFFFFFFFFFFFFFDB`. The highest bit is the sign bit: 1 means negative. The result of `8 + (-37)` is `-29`, which is `0xFFFFFFFFFFFFFFE3` in memory.

### Little-endian representation of `qword_value`

`qword_value` is `0x1122334455667788`. In memory the **least significant byte is stored first** (at the lowest address):

| Address offset | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 |
|---|---|---|---|---|---|---|---|---|
| Byte | `88` | `77` | `66` | `55` | `44` | `33` | `22` | `11` |

![Little-endian bytes of qword_value](docs/screenshots/05_little_endian.png)

---

## D. Implementation and Results

### Data transfer instructions

- `mov rdx, [qword_value]`: copies 8 bytes from memory into a register. Square brackets mean "the content of the memory location", not its address.
- `movzx rax, byte [byte_value]`: reads 1 byte and writes it into a 64-bit register, filling the upper bits with zeros (zero extension).
- `movzx rbx, word [word_value]`: the same for a 2-byte word.
- `mov ecx, [dword_value]`: reads 4 bytes into `ecx`. In x86-64, writing to a 32-bit register automatically clears the upper 32 bits of the full 64-bit register, so no `movzx` is needed.
- `mov [byte_copy], rax` (and the other `*_copy` stores): writes a register into a memory location. This shows the difference between a **register operand** (`rax`) and a **memory operand** (`[byte_copy]`).
- The program then compares copies with the originals using `cmp` and prints a flag (`1` = match).

### Arithmetic instructions

| Operation | Instruction | Notes |
|---|---|---|
| Addition | `add rax, [second_number]` | `rax = rax + 8` |
| Subtraction | `sub rax, [second_number]` | `rax = rax - 8` |
| Multiplication | `imul rax, [second_number]` | `rax = rax * 8` |
| Unsigned division | `div rbx` | Divides the 128-bit value `rdx:rax` by `rbx`. Quotient goes to `rax`, remainder to `rdx`. `rdx` must be cleared first with `xor edx, edx`. |
| Multiply by constant | `imul rax, rax, MULTIPLIER` | `MULTIPLIER` is replaced by `3` at assembly time. |
| Signed addition | `add rax, [second_number]` | `-37 + 8 = -29`. `add` works the same for signed and unsigned numbers; only the interpretation differs. |

### Expected and actual results

| Operation | Expected | Actual (SASM) |
|---|---|---|
| Addition (125 + 8) | 133 | 133 |
| Subtraction (125 - 8) | 117 | 117 |
| Multiplication (125 * 8) | 1000 | 1000 |
| Division, quotient | 15 | 15 |
| Division, remainder | 5 | 5 |
| 8 * MULTIPLIER | 24 | 24 |
| Signed addition (8 + -37) | -29 | -29 |

### Screenshots

**Registers after loading values from memory**

![Registers after loading](docs/screenshots/01_registers_loaded.png)

**Memory after storing values in `.bss`**

![Memory after storing](docs/screenshots/02_memory_stored.png)

**Division result (`rax` = quotient, `rdx` = remainder)**

![Division result](docs/screenshots/03_division.png)

**All results, including the negative result -29**

![All results](docs/screenshots/04_results_negative.png)

---

## E. Instructions to Assemble and Run

1. Install SASM.
2. Open SASM and go to **Settings**. Select **NASM** as the assembler and **x86-64 (64-bit)** as the mode.
3. Open `src/numeric_inspector.asm` with **File → Open**.
4. Press **Build → Build & Run** (or the green triangle) to assemble and run. The output appears in the Output window.
5. To inspect registers and memory: set a breakpoint (click to the left of a line number), press **Build → Debug** (F5), then enable **Debug → Show registers** and **Debug → Show memory**. In the Memory window type a variable name to see its value.

**Source file:** `src/numeric_inspector.asm`
**Required configuration:** SASM, NASM assembler, x86-64 mode.

---

## Answers to Data Representation Questions

**1. Difference between binary, decimal and hexadecimal.**
They are number systems with different bases. Decimal is base 10 (digits 0-9), binary is base 2 (digits 0 and 1), hexadecimal is base 16 (digits 0-9 and A-F). Computers store everything in binary; hexadecimal is a compact way to write binary, because one hex digit equals exactly 4 bits.

**2. 42 in binary and hexadecimal.**
Binary: `101010` (`0010 1010` as a byte). Hexadecimal: `0x2A`.

**3. Number of bits.**
Byte = 8 bits, word = 16 bits, doubleword = 32 bits, quadword = 64 bits.

**4. Signed vs unsigned.**
Unsigned integers represent only non-negative values (for 8 bits: 0 to 255). Signed integers can be negative or positive, and the highest bit is the sign (for 8 bits: -128 to 127). The same bits can mean different numbers depending on interpretation.

**5. Negative numbers in two's complement.**
Take the binary form of the positive number, invert all bits and add 1. For example, 37 = `00100101`, inverted `11011010`, plus 1 gives `11011011`, which is -37 in 8 bits.

**6. Why little-endian.**
Little-endian stores the least significant byte at the lowest address. This is a design choice of the x86 family. One practical advantage is that the low part of a number is always at the same address no matter what size it is read with, and arithmetic naturally starts from the low byte. For `qword_value = 0x1122334455667788` the bytes in memory are `88 77 66 55 44 33 22 11`.

**7. Register vs memory location.**
A register is a small, very fast storage place inside the CPU, and arithmetic is done in registers. A memory location is a byte (or group of bytes) in RAM with an address. It is much larger but slower to access.

**8. What happens when MOVZX loads into a 64-bit register.**
The smaller source value (8 or 16 bits) is copied into the lowest part of the register and all remaining upper bits are set to zero.

**9. MOV vs MOVZX.**
`MOV` copies data between operands of the same size. `MOVZX` copies a smaller value into a larger register and fills the extra upper bits with zeros.

**10. Role of the instruction pointer and general-purpose registers.**
The instruction pointer (`RIP`) holds the address of the next instruction to execute, so it controls the order in which the program runs. General-purpose registers (`RAX`, `RBX`, `RCX`, `RDX`, etc.) hold data and intermediate results that the instructions work with.

---

## F. Reflection

In this assignment I learned the basic structure of an assembly program: a `.data` section for initialized variables, a `.bss` section for reserved memory, and a `.text` section for code. I learned that the processor works with data through registers, while memory only stores it, so every calculation follows the pattern of loading a value into a register, operating on it, and storing the result back to memory. Instructions connect these two: `mov` moves data, `add`, `sub`, `imul` and `div` change the values in registers. I also learned how data size matters, for example the difference between `movzx` and a plain `mov`, and why `rdx` must be cleared before `div`.

The hardest parts were understanding how `div` uses the register pair `rdx:rax` and how square brackets change the meaning of an operand. Working in assembly is very different from a high-level language: there are no types or loops that are done for you, every detail such as operand size and register usage must be controlled manually, and a small mistake gives wrong results without a helpful error message. On the other hand, it shows clearly what really happens inside the computer when a simple line like `a = b + c` is executed.
