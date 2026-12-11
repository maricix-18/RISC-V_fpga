`timescale 1ns / 1ps

/// here design the logical operation of out decoded instructions
module ALU(
// implement 2 types of instructions
//2 inputs 1 output
// R type (register-register): rd <- rs1 OP rs2 / isALUreg
// I type (register-immediate): rd <- rs1 OP Iimm / isALUimm 
    input [31:0] instr,
    input [31:0] rs2, 
    input [2:0] funct3,
    input [6:0] funct7, // function -- from reference manual - distinguish if the op is imm
    input isALUreg,
    input [31:0] aluIn1, 
    input [31:0] aluIn2, // aluIn1 = rs1, aluIn2 = rs2 or Iimm 
    // !!!! aluin1 and aluin2 without a regiter size fuck up simulation -> Without a width, each input is one bit. 
    output reg [31:0] aluOut,
    output reg takeBranch
    );
    
    /*
funct3 	operation
3'b000 	ADD or SUB // if ALureg testing bit 5 of funct7 (1 for SUB). if ALUImm test bit 5 of instr (0 for aluImm)
3'b001 	left shift
3'b010 	signed comparison (<)
3'b011 	unsigned comparison (<)
3'b100 	XOR
3'b101 	logical right shift or arithmetic right shift for logical or arithmetic right shift, one makes the difference also by testing bit 5 of funct7, 1 for arithmetic shift (with sign expansion) and 0 for logical shift.
3'b110 	OR
3'b111 	AND
    */
    
    wire [4:0] shamt = isALUreg ? rs2[4:0] : instr[24:20]; // shift amount
    always @(*) begin
      case(funct3)
        3'b000: aluOut = (funct7[5] & instr[5]) ? (aluIn1-aluIn2) : (aluIn1+aluIn2);
        3'b001: aluOut = aluIn1 << shamt;
        3'b010: aluOut = ($signed(aluIn1) < $signed(aluIn2));
        3'b011: aluOut = (aluIn1 < aluIn2);
        3'b100: aluOut = (aluIn1 ^ aluIn2);
        3'b101: aluOut = funct7[5]? ($signed(aluIn1) >>> shamt) : (aluIn1 >> shamt);
        3'b110: aluOut = (aluIn1 | aluIn2);
        3'b111: aluOut = (aluIn1 & aluIn2);
      endcase
   end
    
    
    // BRANCHES operations
    //aluIn1 is rs1
   always @(*) begin
      case(funct3)
        3'b000: takeBranch = (aluIn1 == rs2);
        3'b001: takeBranch = (aluIn1 != rs2);
        3'b100: takeBranch = ($signed(aluIn1) < $signed(rs2));
        3'b101: takeBranch = ($signed(aluIn1) >= $signed(rs2));
        3'b110: takeBranch = (aluIn1 < rs2);
        3'b111: takeBranch = (aluIn1 >= rs2);
        default: takeBranch = 1'b0;
      endcase
    end
      
endmodule
