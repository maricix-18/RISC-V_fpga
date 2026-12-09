`timescale 1ns / 1ps

// I want a slower clock to see on the board/leds the effects

/// EXAmple of how we slow downt he clock requency
// board exceeds 450 MHz we round up to 500 MHz
// board clock / 2^(SLOW+1)
// MAX slowdown: 500 MHz / 2^22 = 119.20 Hz --> 8.39 milliseconds 

module Clockworks(
    input  clk, // clock system
    input  reset, // reset button
    
    output clkn,   // clock for the pattern design (slow if SLOW != 0)
    output resetn // start pattern from the beginning
    );
    
    // SLOW gets overwritten from soc.v
    parameter SLOW=0; // start 0 --> system clock

   generate
   
     if(SLOW != 0) begin
        // both reset functionality and slower clock `timescale 1ns / 1ps

        localparam slow_bit=SLOW; // based on the constant provided
        reg [slow_bit:0] slow_CLK = 0; // create a (slow_bit+1)- bit counter   
	 
	    // always poseedge -> trigger only on the possitive side (1 not 0) 
        always @(posedge clk) begin
            // the counter increments every system clock cycle 
            slow_CLK <= slow_CLK + 1;
        end
	 
        // each successive counter bit changes more slowly
        assign clkn = slow_CLK[slow_bit];
    
      end else begin
            assign clkn = clk; // if slow is 0 then use system counter
      end

    // the board assumes reset is high so it inverts it
    assign resetn = !reset; // currently not doing anything
   
    endgenerate

endmodule
