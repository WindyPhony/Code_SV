`timescale 1ns/1ps
module test_bench;
   logic [6:0] opcode;
   logic RegWrite, MemRead;
   logic MemWrite, Branch;
   logic ALUSrc;
   logic [1:0] ALUOp;
   logic MemtoReg;

   control dut (.*);

   initial begin 
      opcode = 7'b000_0000;
      #10;                    // Test R-type
      opcode = 7'b0110011;
      #1;
      if( RegWrite !== 1 || MemRead !== 0 || MemWrite !== 0 || Branch !== 0 || ALUSrc !== 0 || ALUOp !== 2'b10 || MemtoReg !== 0 )begin 
         $display ("=============Fail============");
      end
      #10;                    // Test I-type 
      opcode = 7'b0010011;
      #1;
      if( RegWrite !== 1 || MemRead !== 0 || MemWrite !== 0 || Branch !== 0 || ALUSrc !== 1 || ALUOp !== 2'b10 || MemtoReg !== 0 )begin 
         $display ("=============Fail============");
      end
      #10;                    // Test Load  
      opcode = 7'b0000011;
      #1;
      if( RegWrite !== 1 || MemRead !== 1 || MemWrite !== 0 || Branch !== 0 || ALUSrc !== 0 || ALUOp !== 2'b00 || MemtoReg !== 1 )begin 
         $display ("=============Fail============");
      end
      #10;                    // Test Store 
      opcode = 7'b0100011;
      #1;
      if( RegWrite !== 0 || MemRead !== 0 || MemWrite !== 1 || Branch !== 0 || ALUSrc !== 1 || ALUOp !== 2'b00 || MemtoReg !== 0 )begin 
         $display ("=============Fail============");
      end
      #10;                    // Test Branch
      opcode = 7'b1100011;
      #1;
      if( RegWrite !== 0 || MemRead !== 0 || MemWrite !== 0 || Branch !== 1 || ALUSrc !== 0 || ALUOp !== 2'b01 || MemtoReg !== 0 )begin 
         $display ("=============Fail============");
      end
      #10;                    // Test JAL   
      opcode = 7'b1101111;
      #1;
      if( RegWrite !== 1 || MemRead !== 0 || MemWrite !== 0 || Branch !== 0 || ALUSrc !== 1 || ALUOp !== 2'b00 || MemtoReg !== 0 )begin 
         $display ("=============Fail============");
      end
      #100;
      $finish;
   end

endmodule