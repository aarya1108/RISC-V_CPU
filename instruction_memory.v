module instruction_memory(
    input rst_n,
    input [31:0] a,
    output [31:0] RD
);
reg[31:0] mem[0:1023];

assign RD=(!rst_n)? 32'h0:mem[a[31:2]];

initial begin
    $readmemh("memfile.hex",mem);

end
endmodule
/*a is the 32-bit byte address coming from the PC.
The memory array stores words (4 bytes each), not individual bytes. So to convert from byte address to word index you drop the bottom 2 bits:
*/