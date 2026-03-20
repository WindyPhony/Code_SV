module alu_control(
    input  logic [1:0] ALUOp,
    input  logic [2:0] funct3,
    input  logic funct7_5,

    output logic [3:0] alu_op
);

    always_comb begin 
        case (ALUOp) 
        00: alu_op = 4'b0000;
        01: alu_op = 4'b0001;
        10: begin 
            case(funct3) 
                000: alu_op = (funct7_5) ? 4'b0001 : 4'b0000;
                001: alu_op = 4'b0111;
                010: alu_op = 4'b0101;
                011: alu_op = 4'b0110;
                100: alu_op = 4'b0111;
                101: alu_op = (funct7_5) ? 4'b1001 : 4'b1000;
                110: alu_op = 4'b0011;
                111: alu_op = 4'b0010;
            endcase
        end
        default: alu_op = 4'b0000;
        endcase
    end


endmodule