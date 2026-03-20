module control(
    input logic [6:0] opcode,
    output logic RegWrite, MemRead,
    output logic MemWrite, Branch,
    output logic ALUSrc,
    output logic [1:0] ALUOp,
    output logic MemtoReg
);

    always_comb begin 
        unique case (opcode)
            7'b0110011: begin                       // R-type
                RegWrite = 1; MemRead = 0;
                MemWrite = 0; Branch  = 0;
                ALUSrc   = 0; ALUOp    = 2'b10;     // theo funct
                MemtoReg = 0;
            end
            7'b0010011: begin                       // I-type
                RegWrite = 1; MemRead = 0;
                MemWrite = 0; Branch  = 0;
                ALUSrc   = 1; ALUOp   = 2'b10;      // theo funct
                MemtoReg = 0;
            end
            7'b0000011: begin                       // Load
                RegWrite = 1; MemRead = 1;
                MemWrite = 0; Branch = 0;
                ALUSrc   = 0; ALUOp   = 2'b00;      // add
                MemtoReg = 1;
            end
            7'b0100011: begin                       //Store
                RegWrite = 0; MemRead = 0;
                MemWrite = 1; Branch = 0;
                ALUSrc   = 1; ALUOp   = 2'b00;      // add
                MemtoReg = 0;
            end
            7'b1100011: begin                       //Branch
                RegWrite = 0; MemRead = 0;
                MemWrite = 0; Branch = 1;
                ALUSrc   = 0; ALUOp   = 2'b01;      // sub
                MemtoReg = 0;
            end
            7'b1101111: begin                       //Store
                RegWrite = 1; MemRead = 0;
                MemWrite = 0; Branch = 0;
                ALUSrc   = 1; ALUOp   = 2'b00;      // add
                MemtoReg = 0;
            end
            default: begin 
                RegWrite = 0; MemRead = 0;
                MemWrite = 0; Branch = 0;
                ALUSrc   = 0; ALUOp   = 2'b00;      // add
                MemtoReg = 0;
            end
        endcase
    end

endmodule