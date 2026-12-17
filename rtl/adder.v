//==============================================================================
// Module      : adder
// Project     : 32-bit Single-Cycle RISC-V Processor (CEL-442 DSD Lab CEA)
// Group       : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Description : 32-bit adder, sum = a + b (carry-out discarded).
//               Used for PC + 4 and for the branch target PC + imm.
//==============================================================================
`timescale 1ns/1ps
module adder (
    input  wire [31:0] a,
    input  wire [31:0] b,
    output wire [31:0] sum
);
    assign sum = a + b;
endmodule
