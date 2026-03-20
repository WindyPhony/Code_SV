module alu(
    input  logic [31:0]         a,b,
    input  logic [3:0]          op,

    output logic [31:0]         result,
    output logic                zero        // HIGH WHEN RESULT = 0. USED IN BEQ     
);

    always_comb begin 
        case (op) 
        0000: result = a + b;                               // add, addi, lw, sw, jal
        0001: result = a - b;                               // sub, beq, bne, blt, ...
        0010: result = a & b;                               // and, andi
        0011: result = a | b;                               // or, ori
        0100: result = a ^ b;                               // xor, xori 
        0101: result = ($signed(a) < $signed(b)) ? 1 : 0;   // slt, slti
        0110: result = (a<b);                               // sltu, sltiu  (unsigned)
        0111: result = a << b[4:0];                         // sll, slli
        1000: result = a >> b[4:0];                         // srl, srli
        1001: result = $signed(a) >> b[4:0];                // sra, srai     (Arithmetic)
        endcase
    end

    assign zero = (result ==0);

endmodule