module control_unit(
    input [6:0] op,
    input [6:0] func7,
    input [2:0] func3,
    output [3:0] alu_control,
    output mem_write,
    output reg_write,
    output alu_src,
    output [1:0]result_src,
    output branch,
    output jump,
    output [1:0]imm_src

);
wire [1:0] alu_op;

alu_decoder alu_dec(
    .op(op),
    .func3(func3),
    .func7(func7),
    .ALU_CONTROL(alu_control),
    .alu_op(alu_op)
);

main_decoder main_dec(
    .opcode(op),
    .reg_write(reg_write),
    .imm_src(imm_src),
    .alu_src(alu_src),
    .mem_write(mem_write),
    .result_src(result_src),
    .branch(branch),
    .jump(jump),
    .alu_op(alu_op)
);
endmodule