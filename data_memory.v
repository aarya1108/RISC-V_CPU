module data_memory(
    input clk,
    input rst_n,
    input  WE,
    input [31:0] A,//result from alu for SW, address for LW
    input [31:0] WD,//,write data for SW
    output [31:0] RD// data read out for LW
);

reg [31:0] mem[1023:0];

always@(posedge clk or negedge rst_n)
begin
    if(WE)
    mem[A[31:2]]<=WD;
end
assign RD=(!rst_n)?32'h0:mem[A[31:2]];
endmodule