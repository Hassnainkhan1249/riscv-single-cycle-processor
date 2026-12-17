//==============================================================================
// Module      : imm_gen
// Project     : 32-bit Single-Cycle RISC-V Processor (CEL-442 DSD Lab CEA)
// Group       : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Description : Immediate generator. Extracts the immediate field according
//               to the instruction format (selected by the opcode) and
//               sign-extends it to 32 bits.
//                 I-type (loads, ALU-immediate) : instr[31:20]
//                 S-type (stores)               : instr[31:25] | instr[11:7]
//                 B-type (branches)             : instr[31] | instr[7] |
//                                                 instr[30:25] | instr[11:8] | 0
//               The B-type result is already a byte offset (bit 0 = 0), so no
//               extra shift is needed before the branch-target adder.
//==============================================================================
`timescale 1ns/1ps
module imm_gen (
    input  wire [31:0] instr,
    output reg  [31:0] imm
);
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_IMM    = 7'b0010011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;

    always @(*) begin
        case (instr[6:0])
            OP_LOAD, OP_IMM:
                imm = {{20{instr[31]}}, instr[31:20]};
            OP_STORE:
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            OP_BRANCH:
                imm = {{19{instr[31]}}, instr[31], instr[7],
                       instr[30:25], instr[11:8], 1'b0};
            default:
                imm = 32'h0000_0000;
        endcase
    end
endmodule
