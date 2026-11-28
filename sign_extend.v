module sign_extend(
    input [31:0] in,
    input [1:0] imm_src,
    output reg [31:0] imm_ext
);
localparam I_type=2'b00,
           S_type=2'b01,
           B_type=2'b10,
           J_type=2'b11;

always@(*)
begin
    case(imm_src)
    /*Instruction bits:
        31      20 19  15 14  12 11   7 6      0
        [imm[11:0]][ rs1 ][funct3][ rd  ][opcode]

        Immediate is all in one place — bits[31:20]
        Easy to extract:*/
    I_type:begin
        imm_ext={{20{in[31]}},in[31:20]};
    end

    /*Instruction bits:
        31    25 24  20 19  15 14  12 11   7 6      0
        [imm[11:5]][ rs2 ][ rs1 ][funct3][imm[4:0]][opcode]

        Immediate is SPLIT into two pieces:
        Upper bits: In[31:25] → imm[11:5]
        Lower bits: In[11:7]  → imm[4:0]*/

    S_type:begin
        imm_ext={{20{in[31]}},in[31:25],in[11:7]};
    end

    /*Instruction bits:
        31    25 24  20 19  15 14  12 11      7 6      0
        [imm[12|10:5]][rs2][ rs1][funct3][imm[4:1|11]][opcode]

        Immediate bits are even more scrambled:
        In[31]    → imm[12]
        In[30:25] → imm[10:5]
        In[11:8]  → imm[4:1]
        In[7]     → imm[11]*/
  
    B_type:begin
        imm_ext={{20{in[31]}},in[7],in[30:25],in[11:8],1'b0};
    end
    /*Instruction bits:
       

    J-type is the most scrambled immediate in RISC-V:
        inst[31]    → imm[20]
        inst[30:21] → imm[10:1]
        inst[20]    → imm[11]
        inst[19:12] → imm[19:12]
        imm[0]      = 0  (always, 2-byte aligned)*/
    J_type:begin
        imm_ext={{12{in[31]}},in[19:12],in[20],in[30:21],1'b0};
    end
    default:imm_ext=32'h0;
    endcase
end
endmodule
/*I-type [31:20] → simple, all together
┌────────────┬─────┬──────┬─────┬────────┐
│ imm[11:0]  │ rs1 │func3 │ rd  │ opcode │
└────────────┴─────┴──────┴─────┴────────┘

S-type → split around rd field
┌─────────┬─────┬─────┬──────┬──────────┬────────┐
│imm[11:5]│ rs2 │ rs1 │func3 │ imm[4:0] │ opcode │
└─────────┴─────┴─────┴──────┴──────────┴────────┘

B-type → most scrambled (keeps rd position free)
┌──────────┬─────┬─────┬──────┬──────────┬────────┐
│imm[12|   │ rs2 │ rs1 │func3 │imm[4:1|  │ opcode │
│   10:5]  │     │     │      │      11] │        │
└──────────┴─────┴─────┴──────┴──────────┴────────┘

J-type → most scrambled (keeps rd position free)
┌──────────────┬─────┬──────┬──────────────┬────────┐
│imm[20|10:1| │ rs1 │func3 │imm[19:12|  │ opcode │
│    11|19:12]│     │      │      11]      │        │
└──────────────┴─────┴──────┴──────────────┴────────┘
*/
