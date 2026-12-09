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
    output execute_flag // execute flag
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
    initial begin
        // load instruction set from a header file
        `include "InstructionSet.vh"
         state = FETCH_INSTR; //--> initialise state, for simulation only
    end
    
    assign fetch_flag = (state == FETCH_REGS); // 1 = yes
    assign execute_flag = (state == EXECUTE); // 1= yes
    
     // create a state machine --> this uses the same clock from the pipeline
     always @(posedge clk) begin
        if(!reset) begin
            PC <= 0;
            state <= FETCH_INSTR;
          
        end else begin
	       case(state)
	           FETCH_INSTR: begin
	               state <= FETCH_REGS; // signal to fetch source register  
	               instr <= MEM[PC];  // fetch instruction
	           end     
	           FETCH_REGS:  state <= EXECUTE; // instruction and registers are ready for aLU execution
	                       // execute_flag becomes ready to execute operations
	           EXECUTE: begin // ready for next instruction
	               if(pc_flag)  PC <= PC+1; // the program counter is only incremented if instruction is not SYSTEM aka break
	               state <= FETCH_INSTR; // ready for next instruction
	           end
	       endcase
        end
       end      
     
endmodule
