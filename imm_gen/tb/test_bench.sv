`timescale 1ns/1ps
module test_bench;
   logic [31:0] instr;
   logic [31:0] imm;
   
   imm_gen dut(.*);

   initial begin 
      instr = 0;
      #10;
      
      // addi x1, x0, 5
      instr = {12'h005,5'b00000,5'b00001,3'b000,7'b0010011};
      #1;
      if(imm !== 32'h0000_0005)begin 
         $display("Fail: add x1, x0, 5 Exp imm = 32'h0000_0005, Act: imm = 32'h%h", imm);
      end else begin
         $display("PASS: add x1, x0, 5 Exp imm = 32'h0000_0005, Act: imm = 32'h%h", imm);
      end


      #50;
      $finish;
   end


endmodule