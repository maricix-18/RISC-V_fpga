// from file:///home/maria/Downloads/riscv-spec-20191213-1.pdf 
// page 130\

// load instruction in memory
PC = 0;

// add x0, x0, x0
//                   rs2   rs1  add  rd   ALUREG
instr = 32'b0000000_00000_00000_000_00000_0110011; // Three-registers ALU ops,

// add x1, x0, x0
//                    rs2   rs1  add  rd  ALUREG
MEM[0] = 32'b0000000_00000_00000_000_00001_0110011;

// addi x1, x1, 1
//             imm         rs1  add  rd   ALUIMM
MEM[1] = 32'b000000000001_00001_000_00001_0010011; // Two-registers ALU ops,
// addi x1, x1, 1
//             imm         rs1  add  rd   ALUIMM
MEM[2] = 32'b000000000001_00001_000_00001_0010011;
// addi x1, x1, 1
//             imm         rs1  add  rd   ALUIMM
MEM[3] = 32'b000000000001_00001_000_00001_0010011;
// addi x1, x1, 1
//             imm         rs1  add  rd   ALUIMM
MEM[4] = 32'b000000000001_00001_000_00001_0010011;
// lw x2,0(x1)
//             imm         rs1   w   rd   LOAD
MEM[5] = 32'b000000000000_00001_010_00010_0000011; // Memory-to-register
// sw x2,0(x1)
//             imm   rs2   rs1   w   imm  STORE
MEM[6] = 32'b000000_00010_00001_010_00000_0100011; // Register-to-memory

// break                                  SYSTEM
MEM[7] = 32'b000000000001_00000_000_00000_1110011; // system calls, breakpoints
