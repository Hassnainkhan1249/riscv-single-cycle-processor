//==============================================================================
// Module      : alu_control
// Project     : 32-bit Single-Cycle RISC-V Processor (CEL-442 DSD Lab CEA)
// Group       : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Description : ALU control unit. Generates the 4-bit ALU operation code from
//               ALUOp (main control), funct3 (instr[14:12]) and funct7 bit 5
//               (instr[30]).
//                 ALUOp 00 -> ADD  (lw / sw address calculation)
//                 ALUOp 01 -> SUB  (beq / bne comparison)
//                 ALUOp 10 -> R-type, decided by funct3 and funct7[5]
//                 ALUOp 11 -> I-type ALU, decided by funct3
//                            (funct7[5] used only to tell srai from srli;
//                             addi never becomes a subtract)
//==============================================================================
`timescale 1ns/1ps
module alu_control (
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire       funct7_5,
    output reg  [3:0] alu_ctrl
);
    localparam ALU_AND  = 4'b0000;
    localparam ALU_OR   = 4'b0001;
    localparam ALU_ADD  = 4'b0010;
    localparam ALU_XOR  = 4'b0011;
    localparam ALU_SLL  = 4'b0100;
    localparam ALU_SRL  = 4'b0101;
    localparam ALU_SUB  = 4'b0110;
    localparam ALU_SLT  = 4'b0111;
    localparam ALU_SRA  = 4'b1000;
    localparam ALU_SLTU = 4'b1001;

    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = ALU_ADD;
            2'b01: alu_ctrl = ALU_SUB;
            default: begin                       // 10 = R-type, 11 = I-type
                case (funct3)
                    3'b000: alu_ctrl = (alu_op == 2'b10 && funct7_5) ? ALU_SUB : ALU_ADD;
                    3'b001: alu_ctrl = ALU_SLL;
                    3'b010: alu_ctrl = ALU_SLT;
                    3'b011: alu_ctrl = ALU_SLTU;
                    3'b100: alu_ctrl = ALU_XOR;
                    3'b101: alu_ctrl = funct7_5 ? ALU_SRA : ALU_SRL;
                    3'b110: alu_ctrl = ALU_OR;
                    3'b111: alu_ctrl = ALU_AND;
                    default: alu_ctrl = ALU_ADD;
                endcase
            end
        endcase
    end
endmodule
