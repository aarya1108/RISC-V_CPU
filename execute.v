module execute_cycle(
    input clk,
    input rst_n,
    //forwarding inputs for alu operands
    input [31:0]resultW,// result from Writeback for forwarding
    input [1:0]forwardA_E,
    input [1:0]forwardB_E,
    input [31:0] alu_resultM,// result from Memory for forwarding
    //control signals
    input mem_writeE,
    input reg_writeE,
    input alu_srcE,
    input branchE,
    input jumpE,
    input [1:0]result_srcE,
    input [3:0] alu_controlE,
    //forward pc 
    input [31:0]PC_Plus4E,
    input [31:0] PC_E,
    //register values
    input [31:0] RD1_E,
    input [31:0] RD2_E,
    input [31:0] Imm_Ext_E,
    input [4:0] RS1_E,
    input [4:0] RS2_E,
    input [4:0] RD_E,
    //outputs to mem stage

    output mem_writeM,
    output reg_writeM,
    output [1:0]result_srcM,
    output [31:0]alu_resultM_out, // ALU result (address or computation)
    output [4:0] RD_M,
    output [31:0] write_dataM,// data to store (for SW)
    output [31:0] PC_Plus4M,

    //branch signals
    output PCsrcE,
    output [31:0] PCtargetE
    
);

wire [31:0] srcA;// final ALU input A after forwarding
wire [31:0] srcB;// rs2 after forwarding, before ALUSrc mux
wire [31:0] srcB_interim;// final ALU input B after ALUSrc mux
wire [31:0] result_E; // ALU computation result
wire zeroE;// ALU zero flag for branch

reg [1:0]result_srcE_r;
reg mem_writeE_r;
reg reg_writeE_r;
reg [4:0]RD_E_r;
reg [31:0]PCPlus4E_r;
reg [31:0] resultE_r;// for forwarding to decode stage for jalr instruction
reg [31:0] RD2_E_r;// for store data

//forwading logic for srcA(rs1)

mux_3_by_1 forwardA_mux(
    .a(RD1_E),
    .b(resultW),
    .c(alu_resultM),
    .s(forwardA_E),
    .d(srcA)
);

//forwarding logic for srcB(rs2)

mux_3_by_1 forwardB_mux(
    .a(RD2_E),
    .b(resultW),
    .c(alu_resultM),
    .s(forwardB_E),
    .d(srcB_interim)
);

//forwarding logic for choosing btw register or immediate

mux alu_src_mux(
    .a(srcB_interim),
    .b(Imm_Ext_E),
    .s(alu_srcE),
    .c(srcB)
);

//instantiation of ALU

alu ALU(
    .a(srcA),
    .b(srcB),
    .alu_control(alu_controlE),
    .result(result_E),
    .zero(zeroE),
    .overflow(),
    .carry(),
    .negative()
);

//branch target calculation

pc_adder branch_target_calculator(
    .a(PC_E),
    .b(Imm_Ext_E),
    .c(PCtargetE)
);

always@(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        reg_writeE_r<=1'b0;
        mem_writeE_r<=1'b0;
        result_srcE_r<=1'b0;
        RD_E_r<=5'b0;// for forwarding to decode stage for jalr instruction
        PCPlus4E_r<=32'b0;
        resultE_r<=32'b0;//alu result for (jalr instruction)
        RD2_E_r<=32'b0;//for write data in store instruction
    end
    else begin
        reg_writeE_r<=reg_writeE;
        mem_writeE_r<=mem_writeE;
        result_srcE_r<=result_srcE;
        RD_E_r<=RD_E;// for forwarding to decode stage for jalr instruction
        PCPlus4E_r<=PC_Plus4E;
        resultE_r<=result_E;//alu result for (jalr instruction)
        RD2_E_r<=srcB_interim;//for write data in store instruction
        

    end

end
assign reg_writeM=reg_writeE_r;
assign mem_writeM=mem_writeE_r;
assign result_srcM=result_srcE_r;
assign PC_Plus4M=PCPlus4E_r;
assign alu_resultM_out=resultE_r;
assign RD_M=RD_E_r;
assign write_dataM=RD2_E_r;
assign PCsrcE=(branchE & zeroE)|jumpE;

endmodule