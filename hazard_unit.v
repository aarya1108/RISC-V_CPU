module hazard_unit (
    input rst_n,
    //from memory
    input reg_writeM,
    input [4:0] RD_M,
    // from writeback
    input reg_writeW,
    input [4:0] RD_W,
    //from execute the rs1 and rs2 addresses
    input [4:0] RS1_E,
    input [4:0] RS2_E,
    
    output reg [1:0]forwardA_E,
    output reg [1:0]forwardB_E,

    //for load-use stall logic
    input [1:0] result_srcE,
    input [4:0] RS1_D,
    input [4:0] RS2_D,
    input [4:0] RD_E,
    output reg stall_f      );

localparam NO_FORWARD=2'b00;
localparam WB_FORWARD=2'b01;
localparam MEM_FORWARD=2'b10;

always@(*)
begin
    if(rst_n==0)
        forwardA_E=NO_FORWARD;
         // Memory hazard — higher priority
    else if (reg_writeM && (RD_M!=5'h00) && RD_M==RS1_E) 
        forwardA_E=MEM_FORWARD;
        // Writeback hazard — lower priority
    else if (reg_writeW && (RD_W!=5'h00) && RD_W==RS1_E)
        forwardA_E=WB_FORWARD;
        else
        forwardA_E=NO_FORWARD;
end

always@(*)
begin
    if(rst_n==0)
        forwardB_E=NO_FORWARD;
         // Memory hazard — higher priority
    else if (reg_writeM  && (RD_M!=5'h00) && RD_M==RS2_E) 
        forwardB_E=MEM_FORWARD;
        // Writeback hazard — lower priority
    else if (reg_writeW && (RD_W!=5'h00)  && RD_W==RS2_E)
        forwardB_E=WB_FORWARD;
        else 
        forwardB_E=NO_FORWARD;
end

always@(*)
begin
    if(result_srcE==2'b01 && (RS1_D==RD_E || RS2_D==RD_E) && RD_E!=5'h00)
    stall_f=1;
    else 
    stall_f=0;
end

endmodule