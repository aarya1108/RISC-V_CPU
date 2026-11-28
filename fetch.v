module fetch_cycle(
    input clk,
    input rst_n,
    //stall logic
    input stall_f,
    output stall_d,
    //branch logic
    input PCsrcE,            // branch taken signal from Execute
    input [31:0] PCtargetE, // branch target from Execute
    output  [31:0] PC_D,      // to decode stage
    output  [31:0] PC_Plus4D, // same
    output  [31:0] instrD    // same
);

wire [31:0] PC_F;          // next PC value (chosen by mux)
wire [31:0] PCF;           // current PC value
wire [31:0] PCPlus4F;      // current PC + 4
wire [31:0] instrF;        // instruction from memory
//pipeline register from IF to ID
reg [31:0] PCF_reg;
reg [31:0] PCPlus4F_reg;
reg [31:0] instrF_reg;


//instantiation

mux PC_mux(
    .a(PCPlus4F),
    .b(PCtargetE),
    .s(PCsrcE),
    .c(PC_F)
);

pc_adder pc_adder(
    .a(PCF),
    .b(32'h00000004),
    .c(PCPlus4F)
);

pc program_counter(
    .clk(clk),
    .rst_n(rst_n),
    .pc_next(PC_F),
    .PC(PCF),
    .stall_f(stall_f)
);

instruction_memory IMEM(
    .rst_n(rst_n),
    .a(PCF),
    .RD(instrF)
);
always@(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        instrF_reg  <=32'h00000000;
        PCF_reg     <=32'h00000000;
        PCPlus4F_reg<=32'h00000000;
    end
        else if (!stall_f)
         begin
            instrF_reg    <=instrF;
            PCF_reg       <=PCF;
            PCPlus4F_reg <=PCPlus4F;
        end
end
assign instrD       =instrF_reg;
assign PC_D          =PCF_reg;
assign PC_Plus4D     =PCPlus4F_reg;
assign stall_d       =stall_f;  
endmodule
