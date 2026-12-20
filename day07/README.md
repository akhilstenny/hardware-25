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
