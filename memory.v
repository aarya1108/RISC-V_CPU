module memory_cycle(
    input clk,
    input rst_n,

    //control signals from execute stage
    input mem_writeM,
    input reg_writeM,
    input [1:0]result_srcM,
    //data from execute stage
    input [31:0] alu_resultM,
    input [4:0] RD_M,
    input [31:0] write_dataM,
    input [31:0] PC_Plus4M,

    //outputs to writeback stage
    output [31:0] PC_Plus4W,
    output reg_writeW,  
    output [1:0]result_srcW,
    output [31:0] alu_resultW,
    output [4:0] RD_W,
    output [31:0] read_dataW// data loaded from memory (LW)

);
// data loaded from memory (LW)
wire [31:0] read_dataM;
//pipleine registers for mem stage outputs to writeback stage
reg mem_writeM_r;
reg  reg_writeM_r;
reg [1:0]  result_srcM_r;
reg [31:0] alu_resultM_r;
reg [4:0]  RD_M_r;
reg [31:0] read_dataM_r;
reg [31:0] PCPlus4M_r;

//instantise data memory
data_memory datamem(
    .clk(clk),
    .rst_n(rst_n),
    .WE(mem_writeM),// 1=write (SW), 0=read (LW) or no access
    .A(alu_resultM),// data to write for SW
    .WD(write_dataM), // address for both read and write
    .RD(read_dataM) // data read out for LW
);

always@(posedge clk or negedge rst_n)
begin
    if(!rst_n)begin
    mem_writeM_r<=0;
    reg_writeM_r<=0;
    result_srcM_r<=0;
    alu_resultM_r<=0;
    RD_M_r<=0;
    read_dataM_r<=0;
    PCPlus4M_r<=0;
    end
    else begin
        mem_writeM_r<=mem_writeM;
        reg_writeM_r<=reg_writeM;
        result_srcM_r<=result_srcM;
        alu_resultM_r<=alu_resultM;
        RD_M_r<=RD_M;
        read_dataM_r<=read_dataM;
        PCPlus4M_r<=PC_Plus4M;
    end
end

assign PC_Plus4W=PCPlus4M_r;
assign reg_writeW=reg_writeM_r;
assign result_srcW=result_srcM_r;
assign alu_resultW=alu_resultM_r;
assign RD_W=RD_M_r;
assign read_dataW=read_dataM_r;

endmodule
