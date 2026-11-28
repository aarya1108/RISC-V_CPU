module tb;
reg rst_n;
reg clk;
initial clk=0;
always #5 clk =~clk;

initial begin
    $dumpfile("pipeline_top.vcd");
    $dumpvars(0,tb.uut);
    $dumpvars(0,tb.uut.fetch);
    $dumpvars(0,tb.uut.decode);
    $dumpvars(0,tb.uut.execute);
    
end

initial begin
    #205; // just after reset
    repeat(10) begin
        @(posedge clk);
        $display("t=%0t PC_F=%h instrD=%h", $time, uut.fetch.PCF, uut.instrD);
    end
end 

initial begin
    rst_n=1'b0;
    #200;
    rst_n=1'b1;
    #2000;
$finish;
end

initial begin
    #1800;
    $display("=== Final Register Values ===");
    $display("x1 = %0d (expect 40 = JAL return addr)", uut.decode.regfile.register[1]);
    $display("x2 = %0d (expect 10)", uut.decode.regfile.register[2]);
    $display("x3 = %0d (expect 15)", uut.decode.regfile.register[3]);
    $display("x4 = %0d (expect 15)", uut.decode.regfile.register[4]);
    $display("x5 = %0d (expect 20)", uut.decode.regfile.register[5]);
    $display("x6 = %0d (expect 20)", uut.decode.regfile.register[6]);
    $display("x7 = %0d (expect 42)", uut.decode.regfile.register[7]);
end
initial begin
    $monitor("t=%0t stall=%b result_srcE=%b RD_E=%0d RS1_D=%0d RS2_D=%0d instrD=%h",
             $time, uut.stall_f, uut.result_srcE, 
             uut.RD_E, uut.RS1_D, uut.RS2_D, uut.instrD);
end
pipeline_top uut(
    .clk(clk),
    .rst_n(rst_n)
);

endmodule