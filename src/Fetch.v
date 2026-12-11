// this module holds the fetching step of the processor
// via program counter, we load instructions from instruction memory
module Fetch(
    input clk,
    input reset,
    input pc_flag, // 1- advance, 0-don' advance
    
    //32 bit instruction set register
    output reg [31:0] PC, // program counter
    output reg [31:0] instr, // current instruction
    output reg [0:1] state, // which step the processor is at
    
    output fetch_flag, // fetch register flag
    output execute_flag, // execute flag
    
    // for jump statements
   input [31:0] nextPC,
   input jump_flag,
   input branch_flag
);
        
    // 32 bit intruction set: registers for intr memory  
    reg [31:0] MEM [0:255]; 
    
    localparam FETCH_INSTR = 0;
    localparam FETCH_REGS  = 1;
    localparam EXECUTE     = 2;
    
    /*An initial block is not synthesizable and hence cannot be converted into
        a hardware schematic with digital elements. Hence initial blocks do not 
        serve much purpose than to be used in simulations. These blocks are 
        primarily used to initialize variables and drive design ports with 
        specific values*/
//    initial begin
//        // load instruction set from a header file
//        `include "InstructionSet.vh"
//      state = FETCH_INSTR; //--> initialise state, for simulation only
//    end
    
    //  Instead of translating each binary, use an assmebler to do that for you
    // this is given by Bruno Levy.
    `include "riscv_assembly.v"
    
    initial begin
        state = FETCH_INSTR;
        PC = 0;
        instr = 32'b0000000_00000_00000_000_00000_0110011;
        L0_ = 12;
        memPC = 0;
            /* we need to specify with this particular assembler the value of L0 label. 
            as we set the label after the first instruction is points to the beginning of RAM x0 + 4 (one 32 bit word)
            --For longer programs with many labels, you can let the labels uninitialized (integer L0_;)
             then the first time you run the program, it will compute and display the values to be used for the labels. 
              
            */
        ADD(x0,x0,x0); // pc 0
        ADD(x1,x0,x0); // pc 4
        ADDI(x2,x0,32); // pc 8 //--> add 0+32 to register x2
        
        Label(L0_); 
        ADDI(x1,x1,1); // pc =12 // increase x1 value from 0
        
        BNE(x1,x2,LabelRef(L0_)); //pc = 16// branch if not equal, until x1 is not equal to x2 = 32 --> go branch to Label L0 
                                  // which as the offset label is 8, we go back one
        //JAL(x0,LabelRef(L0_)); // LabelRef() function computes the label's offset relative to the current program counter.
        // program doesn t go beyong this point keeps going back one step and increment x1
        EBREAK();
        ADDI(x1,x1,1);
        ADDI(x1,x1,1);
        ADDI(x1,x1,1);
        ADD(x2,x1,x0);
        ADD(x3,x1,x2);
        SRLI(x3,x3,3);
        SLLI(x3,x3,31);
        SRAI(x3,x3,5);
        SRLI(x1,x3,26);
        EBREAK();
        endASM(); //checks the validity of all the labels and exits simulation whenever an invalid label is detected. 
    end 


    assign fetch_flag = (state == FETCH_REGS); // 1 = yes
    assign execute_flag = (state == EXECUTE); // 1 = yes
    
     // create a state machine --> this uses the same clock from the pipeline
     always @(posedge clk) begin
        if(!reset) begin
            PC <= 0;
            state <= FETCH_INSTR;
          
        end else begin
	       case(state)
	           FETCH_INSTR: begin
	               instr <= MEM[PC[31:2]]; // fetch instruction address
	               state <= FETCH_REGS; // signal to fetch source register  
	               //instr <= MEM[PC];  // fetch instruction index
	           end     
	           FETCH_REGS:  state <= EXECUTE; // instruction and registers are ready for aLU execution
	                       // execute_flag becomes ready to execute operations
	           EXECUTE: begin // ready for next instruction
	               /*
	                   if i want the address of the current instruction. Since each instruction is 32-bits long, it means that:
                        to increment PC, we do PC <= PC + 4 (instead of PC <= PC + 1 as before)
	               */
	               //if(pc_flag) PC <= PC+4;
	               // PC <= PC+1; // the program counter is only incremented if instruction is not SYSTEM aka break
	               // PC -> index of the current instruction. 
	               // for jump instructions now we use nextPC
	               if(pc_flag) begin
	                   if(jump_flag || branch_flag) begin
	                       // if we jump use the new nextPC
	                       PC <= nextPC;
	                   end else PC <= PC + 4; //go to the next instruction
	                 end
	               
	               state <= FETCH_INSTR; // ready for next instruction
	           end
	       endcase
        end
       end      
     
endmodule
