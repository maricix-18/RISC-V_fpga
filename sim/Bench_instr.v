module Bench();
   reg clk;
   wire reset = 0;
   wire [15:0] led;
   reg  RsRx = 1'b0;
   wire RsTx;

   RISC_V uut(
     .clk(clk),
     .reset(reset),
     .led(led),
     .RsRx(RsRx),
     .RsTx(RsTx)
   );

   reg[15:0] prev_LEDS = 0;
   
   
   // for simulation only, use board speed rather than clokn in the main.
   defparam uut.myclockwork.SLOW = 0; // override SLOW back to 0 to not divide
   
   // init memory to 0
   integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            uut.RegisterBank[i] = 0;
    end
       
   
   initial begin
        clk=0;
      forever begin
         #1 clk = ~clk;
         // print when leds change
         if(led != prev_LEDS) begin
            $display("LEDS = %b",led);
         end
         prev_LEDS <= led;
         
         // instruction decoding
//         $display("time=%0t PC=%0d instr=%b", $time, uut.PC, uut.instr);
            $display(
                "time=%0t clkn=%b resetn=%b state=%b fetch_flag=%b pc_flag=%b execute_flag=%b PC=%0d instr=%h jump_flag=%b nextPC=%0d branch_flag=%b",
                $time,
                uut.clkn,
                uut.resetn,
                uut.state,
                uut.fetch_flag,
                uut.pc_flag,
                uut.execute_flag,
                uut.PC,
                uut.instr,
                uut.jump_flag,
                uut.nextPC,
                uut.branch_flag
            );
         if (uut.rdId)   $display("    writeBackData for x1 in decimal %d",uut.writeBackData);
          
         if (uut.fetch_flag) begin
             case (1'b1)
                uut.isALUreg: $display("ALUreg rd=%d rs1=%d rs2=%d funct3=%b",uut.rdId, uut.rs1Id, uut.rs2Id, uut.funct3);
                uut.isALUimm: $display("ALUimm rd=%d rs1=%d imm=%0d funct3=%b",uut.rdId, uut.rs1Id, uut.Iimm, uut.funct3);
                uut.isBranch: $display("BRANCH");
                uut.isJAL:    $display("JAL");
                uut.isJALR:   $display("JALR");
                uut.isAUIPC:  $display("AUIPC");
                uut.isLUI:    $display("LUI");
                uut.isLoad:   $display("LOAD");
                uut.isStore:  $display("STORE");
                uut.isSYSTEM: $display("SYSTEM");
             endcase
             
             if(uut.isSYSTEM) begin
                $finish();
             end
	      end
      end
   end
   
//  // End the simulation after 1000 ns.
//    initial begin
//        #1000;
//        $finish;
//    end
    
endmodule
