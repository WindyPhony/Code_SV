`timescale 1ns/1ps
module test_bench;
    logic [31:0] a,b;
    logic [3:0]  op;

    logic [31:0] result;
    logic zero;

    alu dut (.*);

    initial begin 
        a=  0;
        b=  0;
        op= 0;

        // Test add

        #10;
        a= 5; b = 3; 
        #1;

        if (result !== 32'd8 || zero !== 0)begin 
            $display("Fail: a = 5, b = 3, exp: result = 8, zero = 0, act result = 32'h%h, zero= %b", result, zero);
        end

        // Test add overflow

        #10;
        a= 32'hFFFF_FFFF; b = 1; 
        #1;

        if (result !== 32'd0 || zero !== 1)begin 
            $display("Fail: a = 5, b = 3, exp: result = 0, zero = 0, act result = 32'h%h, zero= %b", result, zero);
        end
        #50;
        $finish;
    end


endmodule