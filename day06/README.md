# Day 06 - RISC-V Assembly (Compiler Explorer)

Ran these on godbolt.org with RISC-V (32-bits) gcc and `-O1` (`-O0` for the last one).

## Instructions
- `add rd, rs1, rs2` -> adds `rs1` and `rs2`, stores the result in `rd`, `PC = PC + 4`
- `addi rd, rs1, imm` -> adds number `imm` to `rs1`, stores the result in `rd`, `PC = PC + 4`
- `lw rd, offset(rs1)` -> loads 4 bytes from memory at `rs1 + offset` into `rd`, `PC = PC + 4`
- `sw rs2, offset(rs1)` -> saves 4 bytes from `rs2` into memory at `rs1 + offset`, `PC = PC + 4`
- `beq rs1, rs2, offset` -> if `rs1 == rs2` (taken), jumps to `PC + offset`; if not (not taken), moves to `PC + 4`

## Why `p[2]` gives `lw a0, 8(a0)`
Memory is byte-addressed, and an `int` takes 4 bytes on 32-bit RISC-V. `p[0]` starts at +0, `p[1]` at +4, and `p[2]` at +8. Since `lw` only works in byte offsets, `p[2]` becomes `2 * 4 = 8`.

## Why the loop uses `bne`
`bne` checks "not done yet" and jumps back to the top of the loop in one line. When the loop finishes, it just falls through to `ret`. Checking `beq` ("done yet") would usually need an extra jump at the end of every pass to go back up.

## Why `-O0` has more `lw` and `sw`
`-O1` keeps `a` and `b` in `a0` and `a1` and returns in 2 instructions. `-O0` skips optimization so debugging works properly, so it saves `a` and `b` to the stack (`sw`), reads them straight back (`lw`) to add them, and also saves/restores `s0`.

