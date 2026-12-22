# Day 07 - Loop done in Ripes

![Ripes showing 55 in x5/t0](screenshot.png)

## Answers

### 1. For 'addi' which parts are used and which sit idle?
-**used:** 'PC', the 'PC+4' adder,'PC Mux','Instr Mem'(fetch),Instruction decoder,'Registers'(reads 'rs1' and writes 'rd'),'Imm Gen'(sign extends the 12 bit immediate to 32 bits), 'ALU'(computes 'rs1+imm'),and thee wirte-back mux back to 'Registers'.
-**idle:** 'Data Mem' is not touched at all(no read,no write - the ALU result bypasses it straight back to 'Registers'). The 'Branch' comparison unit is ignored ('PC Mux' stays on 'PC+4'), and the 'rs2' register read isnt used because those instruction bits hold part of the immediate instead.

### 2. For 'bne' where does the next 'PC' come from?
Our 'bne t1,x0,loop' sits at '0x10' and 'loop' is at '0x08' (offset '-8' bytes).
-**taken('t1!=0'):** from the ALU, which computes 'PC+immediate'('0x10 +(-8)=0x08'). The 'Branch' unit tells the 'PC Mux' to pick this target address.
-**not taken('t1==0'):** from the 'PC+4' adder('0x10+4=0x14'), falling through to the next slot.

### 3. Why is '0x37' equal to '55'?
'0x' means hexadecimal(base 16) so 3*16+7*1=55

### 4. How many clock cycles does the whole program take?
-Setup: 2 instructions('addi t0,x0,0' and addi t1,x0,10')
-Loop body: 3 instructions('add','addi','bne') x 10 passes=30 instructions
-Total 32 instructions
On single cycle processor every instruction finisihed in 1 clock cycles so the whole program takes 32 clock cycles


## Instruction Decode Notes (RV32I)

### `0x006282b3` — `add x5, x5, x6` (R-type)

Binary: `0000 0000 0110 0010 1000 0010 1011 0011`

| Field | Bits | Binary | Value |
| :--- | :---: | :---: | :--- |
| `funct7` | `[31:25]` | `0000000` | `0x00` (`add`) |
| `rs2` | `[24:20]` | `00110` | `x6` (`t1`) |
| `rs1` | `[19:15]` | `00101` | `x5` (`t0`) |
| `funct3` | `[14:12]` | `000` | `0` (`add`/`sub` family) |
| `rd` | `[11:7]` | `00101` | `x5` (`t0`) |
| `opcode` | `[6:0]` | `0110011` | `0x33` (R-type ALU) |

### `0xfff30313` — `addi x6, x6, -1` (I-type)

Binary: `1111 1111 1111 0011 0000 0011 0001 0011`

| Field | Bits | Binary | Value |
| :--- | :---: | :---: | :--- |
| `imm[11:0]` | `[31:20]` | `111111111111` | `0xfff` (`-1`, sign-extended to `0xffffffff`) |
| `rs1` | `[19:15]` | `00110` | `x6` (`t1`) |
| `funct3` | `[14:12]` | `000` | `0` (`addi`) |
| `rd` | `[11:7]` | `00110` | `x6` (`t1`) |
| `opcode` | `[6:0]` | `0010011` | `0x13` (I-type ALU immediate) |

### The `instr[30]` rule (`add` / `sub` vs `addi`)

- For R-type (`opcode = 7'b0110011`, `funct3 = 3'b000`), `add` and `sub` are separated by `funct7` (`0000000` vs `0100000`) — specifically **`instr[30]`** (`0` = `add`, `1` = `sub`).
- For I-type (`opcode = 7'b0010011`, `funct3 = 3'b000`), there is **no `funct7` field**: bits `[31:20]` hold `imm[11:0]`, so `instr[30]` is `imm[10]`. In `0xfff30313` (`-1`), `instr[30]` is `1`.
- Checking `instr[30]` without gating on the opcode (e.g., `opcode[5] & instr[30]`) mis-decodes `addi x6, x6, -1` as subtraction (`x6 - (-1) = x6 + 1`). Shift-immediates (`srli`/`srai`, `funct3 = 3'b101`) are the I-type exception where `instr[30]` is a control bit.