module alu_decoder(
    input [1:0] alu_op,
    input [2:0] func3,
    input [6:0] func7,
    input [6:0] op,
    output reg [3:0] ALU_CONTROL
    );

localparam ALU_OP_LOAD_STORE=2'b00,
           ALU_OP_BRANCH=2'b01,
           ALU_OP_R_TYPE=2'b10;

localparam ADD=4'b0000,
           SUB=4'b0001,
           AND=4'b0010, 
           OR =4'b0011,
           SLT=4'b0100;
          

always@(*)
begin
    case(alu_op)
    ALU_OP_LOAD_STORE:ALU_CONTROL=ADD;
    ALU_OP_BRANCH: ALU_CONTROL=SUB;
    ALU_OP_R_TYPE:
    begin
        case(func3)
        
            3'b000:ALU_CONTROL=(func7[5]&op[5])?SUB:ADD;
            3'b010:ALU_CONTROL=SLT;
            3'b111:ALU_CONTROL=AND;
            3'b110:ALU_CONTROL=OR;
            default:ALU_CONTROL=ADD;
        
        endcase
    end
    default:ALU_CONTROL=ADD;
    endcase
end
endmodule