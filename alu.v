module alu(
    input [31:0] a,
    input [31:0] b,
    input [3:0] alu_control,
    output reg [31:0] result,
    output  zero,
    output  carry,
    output  overflow,
    output  negative    );

reg [32:0] full_result;

localparam ADD=4'b0000,
           SUB=4'b0001,
           AND=4'b0010, 
           OR=4'b0011,
           SLT=4'b0100;
         

always@(*)
begin
    
    case(alu_control)
    ADD:begin
        full_result={1'b0,a}+{1'b0,b};
        result=full_result[31:0];
    end
        
    SUB:begin
        full_result={1'b0,b}-{1'b0,a};
        result=full_result[31:0];
    end
    AND:result=a&b;
    OR:result=a|b;
    SLT:result=($signed(a)<$signed(b))?1:0;
    default:begin
        result=32'b0;
        full_result=33'b0;
    end
    endcase
    
end
assign zero=(result==0);
assign carry=((alu_control==ADD)||(alu_control==SUB))?full_result[32]:0;
assign overflow=(alu_control==ADD)?(a[31]&&b[31]&&!result[31])||(!a[31]&&!b[31]&&result[31]):
                (alu_control==SUB)?(a[31]&&!b[31]&&!result[31])||(!a[31]&&b[31]&&result[31]):0;
assign negative=result[31];
endmodule
           
