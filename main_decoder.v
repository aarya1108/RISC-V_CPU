/*Should we write to a register?   → RegWrite
What type of immediate is it?      → ImmSrc
Should ALU use immediate or reg?   → ALUSrc
Should we write to memory?         → MemWrite
Should result come from memory?    → ResultSrc
Is this a branch instruction?      → Branch
What category of ALU operation?    → ALUOp*/

module main_decoder( 
    input [6:0] opcode, // 7-bit opcode field from the instruction
    output reg reg_write,
    output reg [1:0]imm_src,
    output reg alu_src, 
    output reg mem_write,
    output reg [1:0]result_src,
    output reg branch,
    output reg jump,
    output reg [1:0] alu_op
);
localparam R_type   = 7'b0110011;
localparam I_type   = 7'b0010011;
localparam LOAD     = 7'b0000011;
localparam STORE    = 7'b0100011;
localparam BRANCH_OP= 7'b1100011;
localparam JAL      = 7'b1101111;

/*HOW IM WRITING 0 AND 1 VALUES IN THE ALWAYS BLOCK
reg_write==>1'b1 for write, 1'b0 for no write in reg
imm_src==>2'b00 for LOAD, R-TYPE & I-type, 2'b01 for STORE immediate, 2'b10 for B-type immediate
alu_src==>1'b0 for register, 1'b1 for immediate
mem_write==>1'b1 for write to memory, 1'b0 for no write to memory
result_src==>1'b0 for ALU result, 1'b1 for memory result
branch==>1'b1 for branch instruction, 1'b0 for non-branch instruction
alu_op==>2'b00 for LOAD & STORE("ADD"), 2'b01 for BRANCH ("SUB"), 2'b10 for AND, 2'b11 for R_type & I_type*/

always@(*)
begin
    case(opcode)
    R_type:begin
        reg_write=1'b1;
        imm_src=2'b00;
        alu_src=1'b0;
        mem_write=1'b0;
        result_src=2'b00;
        branch=1'b0;
        alu_op=2'b10;
        jump=1'b0;
    end
    I_type:begin
        reg_write=1'b1;
        imm_src=2'b00;
        alu_src=1'b1;
        mem_write=1'b0;
        result_src=2'b00;
        branch=1'b0;
        alu_op=2'b10;
        jump=1'b0;
    end
    LOAD:begin
        reg_write=1'b1;
        imm_src=2'b00;
        alu_src=1'b1;
        mem_write=1'b0;
        result_src=2'b01;
        branch=1'b0;
        alu_op=2'b00;
        jump=1'b0;
    end
    STORE:begin
        reg_write=1'b0;
        imm_src=2'b01;
        alu_src=1'b1;
        mem_write=1'b1;
        result_src=2'b00;
        branch=1'b0;
        alu_op=2'b00;
        jump=1'b0;
    end
    BRANCH_OP:begin
        reg_write=1'b0;
        imm_src=2'b10;
        alu_src=1'b0;
        mem_write=1'b0;
        result_src=2'b00;
        branch=1'b1;
        alu_op=2'b01;
        jump=1'b0;
    end
    JAL:begin
        reg_write=1'b1;//writes PC+4 to rd
        imm_src=2'b11;
        alu_src=1'b0;//can be anything since we are not using the ALU result for jal instruction
        mem_write=1'b0;//no memory write for jal instruction
        result_src=2'b10;//to select PC+4 as the value to write to rd
        branch=1'b0;//jal is not a branch instruction
        alu_op=2'b00;//can be anything since we are not using the ALU result for jal instruction
        jump=1'b1;
    end
    default:begin
        reg_write=1'b0;
        imm_src=2'b00;
        alu_src=1'b0;
        mem_write=1'b0;
        result_src=2'b00;
        branch=1'b0;
        alu_op=2'b00;
        jump=1'b0;
    end
    endcase
end
endmodule


/*## Full Signal Truth Table
```
Instruction  RegWrite  ALUSrc  MemWrite  ResultSrc  Branch  ImmSrc  ALUOp
───────────────────────────────────────────────────────────────────────────
ADD/SUB etc     1        0        0          0         0      00      10
ADDI            1        1        0          0         0      00      10
LW              1        1        0          1         0      00      00
SW              0        1        1          0         0      01      00
BEQ             0        0        0          0         1      10      01 */