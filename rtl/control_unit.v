//==============================================================================
// Module      : control_unit
// Project     : 32-bit Single-Cycle RISC-V Processor (CEL-442 DSD Lab CEA)
// Group       : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Description : Main control unit. Decodes the 7-bit opcode (instr[6:0]) and
//               drives the datapath control signals.
//
//   Instr.  opcode   RegWrite ALUSrc MemtoReg MemRead MemWrite Branch ALUOp
//   R-type  0110011     1       0       0        0       0       0     10
//   I-ALU   0010011     1       1       0        0       0       0     11
//   lw      0000011     1       1       1        1       0       0     00
//   sw      0100011     0       1       0        0       1       0     00
//   branch  1100011     0       0       0        0       0       1     01
//   other      -        0       0       0        0       0       0     00
//==============================================================================
`timescale 1ns/1ps
module control_unit (
    input  wire [6:0] opcode,
    output reg        reg_write,
    output reg        alu_src,
    output reg        mem_to_reg,
    output reg        mem_read,
    output reg        mem_write,
    output reg        branch,
    output reg  [1:0] alu_op
);
    localparam OP_RTYPE  = 7'b0110011;
    localparam OP_IMM    = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;

    always @(*) begin
        // safe defaults: no state is changed
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        mem_to_reg = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        branch     = 1'b0;
        alu_op     = 2'b00;
        case (opcode)
            OP_RTYPE: begin
                reg_write = 1'b1;
                alu_op    = 2'b10;
            end
            OP_IMM: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b11;
            end
            OP_LOAD: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                mem_to_reg = 1'b1;
                mem_read   = 1'b1;
            end
            OP_STORE: begin
                alu_src   = 1'b1;
                mem_write = 1'b1;
            end
            OP_BRANCH: begin
                branch = 1'b1;
                alu_op = 2'b01;
            end
            default: ;
        endcase
    end
endmodule
