module pc(
input rst_n,
input clk,
input stall_f,
input [31:0] pc_next,
output reg [31:0] PC

);
always@(posedge clk)
begin
    if(!rst_n)
    begin
        PC<=32'h0;
    end
        else if (!stall_f)
        begin
            PC<=pc_next;
        end
end
endmodule
