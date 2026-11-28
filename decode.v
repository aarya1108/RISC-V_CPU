module decode_cycle(
    input clk,
    input rst_n,
    //stall signals
    input stall_d,
    input flush_e,
    // from decode
    input [31:0] instrD,
    input [31:0] PC_D,
    input [31:0] PC_Plus4D,
    // to ex stage
    output  [31:0] PC_E,
    output  [31:0] PC_Plus4E,
    // from writeback stage
    input regwriteW,    //write enable(WE3)
    input [31:0] resultW,//data to be written to the register file (WD3)
    input [4:0] RDW,    //destination register address for write (A3)
    //to ex stage as control signals
    output mem_writeE,
    output reg_writeE,
    output alu_srcE,
    output [1:0]result_srcE,
    output branchE,
    output jumpE,
    output [3:0] alu_controlE,
    // outputs to ex stage
    output  [31:0] RD1_E,// value of rs1 register
    output  [31:0] RD2_E,
    //extended immmediate to ex stage
    output  [31:0] Imm_Ext_E,
    //outputs to ex stage-addresses
    output  [4:0] RS1_E, // ADDRESS of rs1 (not the value)
    output  [4:0] RS2_E,
    output  [4:0] RD_E,// ADDRESS of rd  (destination)
    output  [4:0] RS1_D, // for hazard detection
    output  [4:0] RS2_D  // for hazard detection
);
// Internal wires — combinational outputs of submodules
wire mem_writeD, reg_writeD, alu_srcD, branchD,jumpD;
wire [1:0] result_srcD;
wire [3:0] alu_controlD;
wire [1:0] imm_src_D;
wire [31:0] RD1_D, RD2_D, Imm_Ext_D;
// ID/EX pipeline registers
reg mem_writeD_reg, reg_writeD_reg, alu_srcD_reg, branchD_reg,jumpD_reg;
reg [1:0] result_srcD_reg;
reg [3:0] alu_controlD_reg;
reg [31:0] RD1_D_reg, RD2_D_reg, Imm_Ext_D_reg;
reg [4:0] RS1_D_reg, RS2_D_reg, RD_D_reg;
reg [31:0] PCD_reg, PCPlus4D_reg;

// Instantiate control unit
control_unit ctrl_unit(
    .op(instrD[6:0]),
    .func3(instrD[14:12]),
    .func7(instrD[31:25]),
    .mem_write(mem_writeD),
    .reg_write(reg_writeD),
    .alu_src(alu_srcD),
    .result_src(result_srcD),
    .branch(branchD),
    .jump(jumpD),
    .imm_src(imm_src_D),
    .alu_control(alu_controlD)
);

// Instantiate register file

reg_file regfile(
    .clk(clk),
    .rst_n(rst_n),
    .WE3(regwriteW),
    .A3(RDW),
    .WD3(resultW),
    .A1(instrD[19:15]),
    .A2(instrD[24:20]),
    .RD1(RD1_D),
    .RD2(RD2_D)
);

// Instantiate sign extend unit

sign_extend sign_ext(
    .in(instrD),
    .imm_src(imm_src_D),
    .imm_ext(Imm_Ext_D)
);

always@(posedge clk or negedge rst_n)
begin
    if(!rst_n || flush_e)
    begin
        reg_writeD_reg<=0;
        mem_writeD_reg<=0;
        alu_srcD_reg<=0;
        result_srcD_reg<=0;
        branchD_reg<=0;
        jumpD_reg<=0;
        alu_controlD_reg<=0;
        Imm_Ext_D_reg<=0;
        RS1_D_reg<=0;
        RS2_D_reg<=0;
        RD_D_reg<=0;
        PCD_reg<=0;
        PCPlus4D_reg<=0;
        RD1_D_reg<=0;
        RD2_D_reg<=0;
    
    end
      else if (stall_d) begin
        // STALL: insert bubble into ID/EX (zero control signals only)
        reg_writeD_reg  <= 0;
        mem_writeD_reg  <= 0;
        alu_srcD_reg    <= 0;
        result_srcD_reg <= 0;  // ← this is the critical one
        branchD_reg     <= 0;
        jumpD_reg       <= 0;
        alu_controlD_reg<= 0;
        // data signals don't matter when control is zeroed
        // but clear them anyway for cleanliness
        RD_D_reg        <= 0;
        RD1_D_reg       <= 0;
        RD2_D_reg       <= 0;
        Imm_Ext_D_reg   <= 0;
        RS1_D_reg       <= 0;
        RS2_D_reg       <= 0;
        PCD_reg         <= 0;
        PCPlus4D_reg    <= 0;
    end
    else 
    begin
        mem_writeD_reg<=mem_writeD;
        reg_writeD_reg<=reg_writeD;
        alu_srcD_reg<=alu_srcD;
        result_srcD_reg<=result_srcD;
        branchD_reg<=branchD;
        jumpD_reg<=jumpD;
        alu_controlD_reg<=alu_controlD;
        Imm_Ext_D_reg<=Imm_Ext_D;
        RS1_D_reg<=instrD[19:15];
        RS2_D_reg<=instrD[24:20];
        RD_D_reg<=instrD[11:7];
        PCD_reg<=PC_D;
        PCPlus4D_reg<=PC_Plus4D;
        RD1_D_reg<=RD1_D;
        RD2_D_reg<=RD2_D;
        
    end
end

assign mem_writeE=mem_writeD_reg;
assign reg_writeE=reg_writeD_reg;
assign alu_srcE=alu_srcD_reg;
assign result_srcE=result_srcD_reg;
assign branchE=branchD_reg;
assign jumpE=jumpD_reg;
assign alu_controlE=alu_controlD_reg;
assign PC_E=PCD_reg;
assign PC_Plus4E=PCPlus4D_reg;
assign RD1_E=RD1_D_reg;
assign RD2_E=RD2_D_reg;
assign Imm_Ext_E=Imm_Ext_D_reg;
assign RS1_E=RS1_D_reg;
assign RS2_E=RS2_D_reg;
assign RD_E=RD_D_reg;
assign RS1_D=instrD[19:15];
assign RS2_D=instrD[24:20];

endmodule