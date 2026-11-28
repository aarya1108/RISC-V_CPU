


module pipeline_top(
    input clk,
    input rst_n );

wire PCsrcE;
wire [31:0] PCtargetE;
wire [31:0] PC_D, PC_Plus4D, instrD;
wire [31:0] PC_E, PC_Plus4E;
wire [31:0] alu_resultM_out;
wire [31:0] resultW;
wire [4:0] RD_W;
wire [4:0] RDW;
wire mem_writeE, reg_writeE, alu_srcE, branchE;
wire mem_writeM, reg_writeM;
wire reg_writeW;
wire regwriteW;
wire [1:0] result_srcE, result_srcM, result_srcW;
wire [3:0] alu_controlE;
wire [31:0] RD1_E, RD2_E, Imm_Ext_E;
wire [4:0] RS1_E, RS2_E, RD_E;
wire [31:0] alu_resultM, write_dataM, PC_Plus4M;
wire [4:0] RD_M;
wire [31:0] alu_resultW, read_dataW,PC_Plus4W;
wire [1:0] forwardA_E, forwardB_E;
//stall signals
wire stall_f, stall_d;
wire [4:0] RS1_D, RS2_D;// for hazard detection 
wire jumpE;


fetch_cycle fetch(
    .clk(clk),
    .rst_n(rst_n),
    .stall_f(stall_f),
    .stall_d(stall_d),
    .PCsrcE(PCsrcE),
    .PCtargetE(PCtargetE),
    .PC_D(PC_D),
    .PC_Plus4D(PC_Plus4D),
    .instrD(instrD)
);

decode_cycle decode(
    .clk(clk),
    .rst_n(rst_n),
    .stall_d(stall_d),
    .flush_e(PCsrcE), // flush on branch taken
    .instrD(instrD),
    .PC_D(PC_D),
    .PC_Plus4D(PC_Plus4D),
    .PC_E(PC_E),
    .PC_Plus4E(PC_Plus4E),
    .regwriteW(regwriteW),
    .resultW(resultW),
    .RDW(RDW),
    .mem_writeE(mem_writeE),
    .reg_writeE(reg_writeE),
    .alu_srcE(alu_srcE),
    .result_srcE(result_srcE),
    .branchE(branchE),
    .jumpE(jumpE),
    .alu_controlE(alu_controlE),
    .RD1_E(RD1_E),
    .RD2_E(RD2_E),
    .Imm_Ext_E(Imm_Ext_E),
    .RS1_E(RS1_E),
    .RS2_E(RS2_E),
    .RD_E(RD_E),
    .RS1_D(RS1_D),//pre forwarding for hazard detection
    .RS2_D(RS2_D)
);

execute_cycle execute(
    .clk(clk),
    .rst_n(rst_n),
    .resultW(resultW),
    .forwardA_E(forwardA_E),
    .forwardB_E(forwardB_E),
    .alu_resultM(alu_resultM),
    .mem_writeE(mem_writeE),
    .reg_writeE(reg_writeE),
    .alu_srcE(alu_srcE),
    .branchE(branchE),
    .jumpE(jumpE),
    .result_srcE(result_srcE),
    .alu_controlE(alu_controlE),
    .PC_Plus4E(PC_Plus4E),
    .PC_E(PC_E),
    .RD1_E(RD1_E),
    .RD2_E(RD2_E),
    .Imm_Ext_E(Imm_Ext_E),
    .RS1_E(RS1_E),
    .RS2_E(RS2_E),
    .RD_E(RD_E),
    .mem_writeM(mem_writeM),
    .reg_writeM(reg_writeM),
    .result_srcM(result_srcM),
    .alu_resultM_out(alu_resultM_out),
    .RD_M(RD_M),
    .write_dataM(write_dataM),
    .PC_Plus4M(PC_Plus4M),
    .PCsrcE(PCsrcE),
    .PCtargetE(PCtargetE)
);

memory_cycle memory(
    .clk(clk),
    .rst_n(rst_n),
    .mem_writeM(mem_writeM),
    .reg_writeM(reg_writeM),
    .result_srcM(result_srcM),
    .alu_resultM(alu_resultM_out),
    .RD_M(RD_M),
    .write_dataM(write_dataM),
    .PC_Plus4M(PC_Plus4M),
    .PC_Plus4W(PC_Plus4W),
    .reg_writeW(reg_writeW),
    .result_srcW(result_srcW),
    .alu_resultW(alu_resultW),
    .RD_W(RD_W),
    .read_dataW(read_dataW)
);

writeback_cycle writeback(

    .PC_Plus4W(PC_Plus4W),
    .result_srcW(result_srcW),
    .alu_resultW(alu_resultW),
    .RD_W(RD_W),
    .read_dataW(read_dataW),
    .resultW(resultW)
);

hazard_unit hazard(
    .rst_n(rst_n),
    .reg_writeM(reg_writeM),
    .RD_M(RD_M),
    .reg_writeW(reg_writeW),
    .RD_W(RD_W),
    .RS1_E(RS1_E),
    .RS2_E(RS2_E),
    .forwardA_E(forwardA_E),
    .forwardB_E(forwardB_E),
    .result_srcE(result_srcE),
    .RS1_D(RS1_D),
    .RS2_D(RS2_D),
    .RD_E(RD_E),
    .stall_f(stall_f)
);
assign RDW=RD_W;// for forwarding to decode stage for jalr instruction
assign alu_resultM=alu_resultM_out;// for forwarding to decode stage for jalr instruction
assign regwriteW=reg_writeW;// for forwarding to decode stage for jalr instruction

endmodule