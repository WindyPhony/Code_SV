module cpu(
    input logic clk,
    input logic rst_n
);
    reg  [31:0] pc ;
    wire [31:0] pc_next;

    // instruction memory
    reg [31:0] imem [0:1023];
    wire [31:0] instr = imem[pc[11:2]];


    //Decode
    wire [4:0] rs1 = instr[19:15];
    wire [4:0] rs2 = instr[24:20];
    wire [4:0] rd  = instr[11:7];

    // Immediate generate

    wire [31:0] imm;

    imm_gen IMM_GEN(
        .instr(instr),
        .imm(imm)
    );

    //Control
    wire RegWrite; 
    wire MemRead;
    wire MemWrite; 
    wire Branch;
    wire ALUSrc;
    wire [1:0] ALUOp;
    wire MemtoReg;
    control CONTROL (
    .opcode(instr[6:0]),
    .RegWrite(RegWrite), 
    .MemRead(MemRead),
    .MemWrite(MemWrite), 
    .Branch(Branch),
    .ALUSrc(ALUSrc),
    .ALUOp(ALUOp),
    .MemtoReg(MemtoReg)
    );

    //registers
    wire [31:0] wdata;
    wire [31:0] rdata1;
    wire [31:0] rdata2;

    regfile REGFILE(
        .clk(clk),
        .rst_n(rst_n),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wdata(wdata),
        .we(RegWrite),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );
    

    // ALU control
    wire [3:0] alu_op;

    alu_control ALU_CONTROL (
    .ALUOp(ALUOp),
    .funct3(instr[14:12]),
    .funct7_5(instr[30]),

    .alu_op(alu_op)
    );

    //ALU
    wire [31:0] b = (ALUSrc) ? imm : rdata2;
    wire zero;
    wire [31:0]result;

    alu ALU(
    .a(rdata1),
    .b(b),
    .op(alu_op),

    .result(result),
    .zero(zero)        // HIGH WHEN RESULT = 0. USED IN BEQ     
    );

    // Data memory

    reg  [31:0] dmem [0:1023];           //  4Kb data memory
    wire [31:0] mem_data;
    always_ff @(posedge clk) begin 
        if(MemWrite)begin 
            dmem [result[11:2]] <= rdata2;
        end
    end
    assign mem_data = (MemRead) ? dmem[result[11:2]] : 32'h0;

    // Program counter

    always_ff @(posedge clk or negedge rst_n)begin 
        if(~rst_n)begin 
            pc <= 0;
        end else begin 
            pc <= pc_next;
        end
    end 

    wire [31:0] branch_target = pc + imm;
    assign pc_next = (zero & Branch) ? branch_target : pc + 4;

    // Memto reg
    // Cần thêm:
    assign wdata = MemtoReg ? mem_data : result;


endmodule
