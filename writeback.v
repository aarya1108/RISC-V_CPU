module writeback_cycle(
    
    // from memory
    input [31:0]PC_Plus4W,
    input [1:0]result_srcW,
    input [31:0]alu_resultW,
    input [4:0] RD_W,
    input [31:0] read_dataW,

    //going to decode and execute

    output [31:0] resultW
    

);

mux_3_by_1 result_mux(
    .a(alu_resultW),
    .b(read_dataW),
    .c(PC_Plus4W),
    .s(result_srcW),
    .d(resultW)
);

endmodule