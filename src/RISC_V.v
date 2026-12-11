`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Created by: Maria B 
// 
// Create Date: 12/07/2026 03:31:47 PM
// Project Name: RISC- V minimal
// Target Devices: basys 3 (artix-7 fam)
// Tool Versions: 2026
// Description: Architecture of a RISC-V processor on a basys-3 board. the pipeline is structured to follow the simple
//              fetch -> decode -> execute -> mem access -> writeback pipeline.
//              As the project progresses it will slowly build up capabilities such as parallellism, jump, branching and halt
//              + whatever more i an fit on the programmable logic
//
// helper sites:
// https://github.com/BrunoLevy/learn-fpga/blob/master/FemtoRV/TUTORIALS/FROM_BLINKER_TO_RISCV/README.md
// https://www.cse.iitd.ac.in/~rijurekha/col216_2025/HandP_RISCV.pdf
// https://digilent.com/reference/programmable-logic/basys-3/reference-manual?srsltid=AY6E960QjVlBIlOo_-UVedD2V15VZA8d3CkUGj5tGRtdL-gC0YTNsyFg
// bunch of stackoverflow and youtube
// AI was kept for file structure and modules handling, and version control, (why is version control so complicated in vivado in 2026)
//////////////////////////////////////////////////////////////////////////////////

// this module holds the pipelining of a risc-v processor
module RISC_V(
    input  clk,         // system clock 
    input  reset,      // reset button
    output reg [15:0] led, // system LEDs - 16
    
    input RsRx, // uart receive
    output RsTx // uart transmit
);

/****************************************
              CLOCK
*****************************************/
    // you can declare and then assign or just wire when assigning 
   wire clkn;    // internal clock -- through clockworks the clock freq goes down
   wire resetn; // internal reset signal, goes low on reset
   
     // Clock work - Divide clock frequency by 2^21
   Clockworks #( // # - adds a delay
     .SLOW(0)
   )myclockwork(
     .clk(clk),
     .reset(reset),
     .clkn(clkn),
     .resetn(resetn)
   );
   
/****************************************
              FETCH
*****************************************/    
    wire [0:1] state;
    wire [31:0] PC;
    wire [31:0] instr;
    
    wire fetch_flag;
    wire pc_flag;
    wire execute_flag;
    
    // for jump instructions
    wire [31:0] nextPC;
    wire jump_flag;
    wire branch_flag;
    
    Fetch myfetch (
        .clk(clkn),
        .reset(resetn),
        .pc_flag(pc_flag),
        .PC(PC),
        .instr(instr),
        .state(state),
        .fetch_flag(fetch_flag),
        .execute_flag(execute_flag),
        .nextPC(nextPC),
        .jump_flag(jump_flag),
        .branch_flag(branch_flag)
    );

/****************************************
              DECODE
*****************************************/
    // declare instructions
    wire isALUreg,isALUimm,isBranch,isJALR,isJAL,isAUIPC,isLUI,isStore,isLoad,isSYSTEM;
    wire [31:0] Uimm, Iimm, Simm, Bimm, Jimm;
    wire [4:0] rs1Id, rs2Id, rdId;
    wire [2:0] funct3;
    wire [6:0] funct7;
    
    // Decode through Decode.v
    Decode mydecoder(
        .instr(instr), // input
        // outputs    
        .isALUreg(isALUreg),
        .isALUimm(isALUimm),
        .isBranch(isBranch),
        .isJALR(isJALR),
        .isJAL(isJAL),
        .isAUIPC(isAUIPC),
        .isLUI(isLUI),
        .isLoad(isLoad),
        .isStore(isStore),
        .isSYSTEM(isSYSTEM),
        .Uimm(Uimm),
        .Iimm(Iimm),
        .Simm(Simm),
        .Bimm(Bimm),
        .Jimm(Jimm),
        .rs1Id(rs1Id),
        .rs2Id(rs2Id),
        .rdId(rdId),
        .funct3(funct3),
        .funct7(funct7)
    );
    
/****************************************
              EXECUTE
*****************************************/
   // The registers bank
   reg [31:0] RegisterBank [0:31];
   
   reg [31:0] rs1,rs2; // two source registers for operation

    wire [31:0] aluIn1 = rs1;
    wire [31:0] aluIn2 = isALUreg ? rs2 : Iimm;
    wire [31:0] aluOut;
 
    wire takeBranch;
    
    ALU myalu(
    .instr(instr),
    .rs2(rs2),
    .funct3(funct3),
    .funct7(funct7),
    .isALUreg(isALUreg),
    .aluIn1(aluIn1),
    .aluIn2(aluIn2),
    .aluOut(aluOut),
    .takeBranch(takeBranch)
    );

/****************************************
              MEMORY
*****************************************/
  
   
/****************************************
              WRiTEBACK
*****************************************/
   // When operation is ready write back and signal
   wire [31:0] writeBackData;
   wire writeBackEn;
   
   // for basic operations 
//   assign writeBackData = aluOut; // data to be written -> obtained from ALU
//   assign writeBackEn = execute_flag && (isALUreg || isALUimm);   // signal that data should be written (operation is over)
   
   // to implement jump instructions
   assign writeBackData = (isJAL || isJALR) ? (PC + 4) : aluOut; // PC + 4 instead of aluout for jumps 
   assign writeBackEn = execute_flag && (isALUreg || isALUimm || isJAL || isJALR );   // signal that data should be written (operation is over)

/****************************************
              PIPELINE - one cycle
*****************************************/
    // jump instructions--> out side block to not create race condition
     /*
    is (isJAL) nextPC = PC+Jimm
    else if (isJALR) nextPC = rs1 + Iimm
    else nextPC = PC + 4 // normal increment
    */
    // reorganise this series to create a jump flag for fetch --> and only increment pc with nextPC if jump, otherwise normal increment
    assign jump_flag = isJAL || isJALR;
    assign branch_flag = isBranch && takeBranch;
    
    assign nextPC = isJAL ? Jimm + PC : 
                    isJALR ? ((rs1 + Iimm) & 32'hFFFFFFFE): // JALR target address --> clear the lowest address bit
                    PC + Bimm ; // branching 
    
    // add branches to nextPC
    
    
    assign pc_flag = execute_flag && !isSYSTEM;
    
    //initial led = 16'h8000;
    
    // call instruction through program counter
    always @(posedge clkn) begin

        if(!resetn) begin 
        // reset registers and leds
            rs1 <= 32'd0; 
            rs2 <= 32'd0;
            led <= 16'd0;
       
        end else begin
            // write to indexed destination register the data
            if (writeBackEn && rdId != 0) begin
                RegisterBank[rdId] <= writeBackData;
                
                 //For displaying what happens.
	            if(rdId == 1) begin // only print x1 register
	              led <= writeBackData[15:0];
                end
            end
            // based on statemachine we populate registers
            if (fetch_flag) begin
                rs1 <= (rs1Id == 0) ? 32'd0 : RegisterBank[rs1Id];
                rs2 <= (rs2Id == 0) ? 32'd0 : RegisterBank[rs2Id];
            end
           
            // writting to rd 0 has no effect - that is always zero
            // singal writeBackEn is asserted when writeBackData should be written into register rd
        end
    end
    
   // blink leds as instructions are read 
   // assign led = isSYSTEM ? 31 : (1 << state); //{PC[0],isALUreg,isALUimm,isStore,isLoad};
   
endmodule
