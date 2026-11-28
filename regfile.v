module reg_file(
    input clk,
    input rst_n,
    //write port    
    input WE3,              //write enable for the register file
    input [4:0] A3,         //destination register address for write 
    input [31:0] WD3,        //data to be written to the register file
    //read port 1
    input [4:0] A1,         //rs1 address
    output [31:0] RD1,  //values of rs1
    //read port 2
    input [4:0] A2,         //rs2 address
    output [31:0] RD2   //values of rs2

);

reg [31:0] register[31:0];
//one per cycle
always@(posedge clk)
begin
    if(WE3 && (A3!==5'h0))
        register[A3]<=WD3;
end
// combinationally read no cycle required
assign RD1=(rst_n==0)? 32'h0:
           (A1==0)?32'h0:register[A1];
assign RD2=(rst_n==0)? 32'h0:
           (A2==0)?32'h0:register[A2];

initial begin
register[0] =32'h0; //x0 is always 0
end
endmodule

