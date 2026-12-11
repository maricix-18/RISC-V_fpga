`timescale 1ns / 1ps


module Decode(
    // decode receives instruction from the core
    input [31:0] instr,
    
    // sends back the decoded instructions
    output isALUreg,
    output isALUimm,
    output isBranch, // beanches are like jumps but we compare two registers and update PC accordingly
    output isJALR,// jump and link register -->  the current PC can be written to a register 
    output isJAL, // jump and link 
    output isAUIPC,
    output isLUI,
    output isLoad,
    output isStore,
    output isSYSTEM,

    output [31:0] Uimm,
    output [31:0] Iimm,
    output [31:0] Simm,
    output [31:0] Bimm,
    output [31:0] Jimm,

    output [4:0] rs1Id,
    output [4:0] rs2Id,
    output [4:0] rdId,

    output [2:0] funct3,
    output [6:0] funct7
);

    // See the table P. 105 in RISC-V manual
    
    // assign values for decoding
    
    // The 10 RISC-V instructions
    assign isALUreg = (instr[6:0] == 7'b0110011); // rd <- rs1 OP rs2   
    assign isALUimm = (instr[6:0] == 7'b0010011); // rd <- rs1 OP Iimm
    assign isBranch = (instr[6:0] == 7'b1100011); // if(rs1 OP rs2) PC<-PC+Bimm
    assign isJALR   = (instr[6:0] == 7'b1100111); // rd <- PC+4; PC<-rs1+Iimm
    assign isJAL    = (instr[6:0] == 7'b1101111); // rd <- PC+4; PC<-PC+Jimm
    assign isAUIPC  = (instr[6:0] == 7'b0010111); // rd <- PC + Uimm
    assign isLUI    = (instr[6:0] == 7'b0110111); // rd <- Uimm   
    assign isLoad   = (instr[6:0] == 7'b0000011); // rd <- mem[rs1+Iimm]
    assign isStore  = (instr[6:0] == 7'b0100011); // mem[rs1+Simm] <- rs2
    assign isSYSTEM = (instr[6:0] == 7'b1110011); // special - break
    
    // The 5 immediate formats
    assign Uimm={    instr[31],   instr[30:12], {12{1'b0}}};
    assign Iimm={{21{instr[31]}}, instr[30:20]};
    assign Simm={{21{instr[31]}}, instr[30:25],instr[11:7]};
    assign Bimm={{20{instr[31]}}, instr[7],instr[30:25],instr[11:8],1'b0};
    assign Jimm={{12{instr[31]}}, instr[19:12],instr[20],instr[30:21],1'b0};

    // Source and destination registers
    assign rs1Id = instr[19:15];
    assign rs2Id = instr[24:20];
    assign rdId  = instr[11:7];

     // function codes
    assign funct3 = instr[14:12];
    assign funct7 = instr[31:25];
   
endmodule

