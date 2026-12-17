//==============================================================================
// Module      : riscv_single_cycle   (TOP LEVEL)
// Project     : 32-bit Single-Cycle RISC-V Processor (CEL-442 DSD Lab CEA)
// Group       : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Description : Integrates all building blocks into a single-cycle RV32I
//               processor. Every instruction is fetched, decoded, executed,
//               accesses memory and writes back within one clock cycle.
//
//   Supported instructions (21):
//     R-type : add sub and or xor sll srl sra slt sltu
//     I-type : addi andi ori xori slli srli srai slti sltiu
//     Memory : lw sw
//     Branch : beq bne
//
//   Debug outputs expose the main internal signals so they can be watched
//   in the simulation waveform.
//==============================================================================
`timescale 1ns/1ps
module riscv_single_cycle #(
    parameter MEM_FILE = "program.mem"
) (
    input  wire        clk,
    input  wire        reset,
    output wire [31:0] pc_out,
    output wire [31:0] instr_out,
    output wire [31:0] alu_result_out,
    output wire [31:0] write_back_out,
    output wire        reg_write_out,
    output wire        mem_write_out
);
    //---------------------------------------------------------------- wires
    wire [31:0] pc, pc_next, pc_plus4, branch_target;
    wire [31:0] instr;
    wire [31:0] read_data1, read_data2, imm;
    wire [31:0] alu_b, alu_result, mem_read_data, write_back;
    wire [3:0]  alu_ctrl;
    wire [1:0]  alu_op;
    wire        reg_write, alu_src, mem_to_reg, mem_read, mem_write, branch;
    wire        zero, branch_cond, pc_src;

    // instruction fields
    wire [6:0] opcode   = instr[6:0];
    wire [4:0] rd       = instr[11:7];
    wire [2:0] funct3   = instr[14:12];
    wire [4:0] rs1      = instr[19:15];
    wire [4:0] rs2      = instr[24:20];
    wire       funct7_5 = instr[30];

    //---------------------------------------------------------------- fetch
    program_counter u_pc (
        .clk(clk), .reset(reset), .pc_next(pc_next), .pc(pc)
    );

    instruction_memory #(.MEM_FILE(MEM_FILE)) u_imem (
        .addr(pc), .instr(instr)
    );

    adder u_pc_adder (
        .a(pc), .b(32'd4), .sum(pc_plus4)
    );

    //---------------------------------------------------------------- decode
    control_unit u_control (
        .opcode(opcode), .reg_write(reg_write), .alu_src(alu_src),
        .mem_to_reg(mem_to_reg), .mem_read(mem_read), .mem_write(mem_write),
        .branch(branch), .alu_op(alu_op)
    );

    register_file u_regfile (
        .clk(clk), .reg_write(reg_write), .rs1(rs1), .rs2(rs2), .rd(rd),
        .write_data(write_back), .read_data1(read_data1), .read_data2(read_data2)
    );

    imm_gen u_imm_gen (
        .instr(instr), .imm(imm)
    );

    //---------------------------------------------------------------- execute
    alu_control u_alu_control (
        .alu_op(alu_op), .funct3(funct3), .funct7_5(funct7_5), .alu_ctrl(alu_ctrl)
    );

    mux2 #(.WIDTH(32)) u_alu_src_mux (
        .in0(read_data2), .in1(imm), .sel(alu_src), .out(alu_b)
    );

    alu u_alu (
        .a(read_data1), .b(alu_b), .alu_ctrl(alu_ctrl),
        .result(alu_result), .zero(zero)
    );

    adder u_branch_adder (
        .a(pc), .b(imm), .sum(branch_target)
    );

    // beq (funct3 = 000) is taken when zero = 1, bne (funct3 = 001) when zero = 0
    assign branch_cond = funct3[0] ? ~zero : zero;
    assign pc_src      = branch & branch_cond;

    mux2 #(.WIDTH(32)) u_pc_mux (
        .in0(pc_plus4), .in1(branch_target), .sel(pc_src), .out(pc_next)
    );

    //---------------------------------------------------------------- memory
    data_memory u_dmem (
        .clk(clk), .mem_read(mem_read), .mem_write(mem_write),
        .addr(alu_result), .write_data(read_data2), .read_data(mem_read_data)
    );

    //---------------------------------------------------------------- write-back
    mux2 #(.WIDTH(32)) u_wb_mux (
        .in0(alu_result), .in1(mem_read_data), .sel(mem_to_reg), .out(write_back)
    );

    //---------------------------------------------------------------- debug
    assign pc_out         = pc;
    assign instr_out      = instr;
    assign alu_result_out = alu_result;
    assign write_back_out = write_back;
    assign reg_write_out  = reg_write;
    assign mem_write_out  = mem_write;
endmodule
