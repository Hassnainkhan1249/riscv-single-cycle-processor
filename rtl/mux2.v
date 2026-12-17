//==============================================================================
// Module      : mux2
// Project     : 32-bit Single-Cycle RISC-V Processor (CEL-442 DSD Lab CEA)
// Group       : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Description : Parameterised 2-to-1 multiplexer (default 32 bits wide).
//               out = sel ? in1 : in0
//               Used three times: ALU source, write-back source, next PC.
//==============================================================================
`timescale 1ns/1ps
module mux2 #(
    parameter WIDTH = 32
) (
    input  wire [WIDTH-1:0] in0,
    input  wire [WIDTH-1:0] in1,
    input  wire             sel,
    output wire [WIDTH-1:0] out
);
    assign out = sel ? in1 : in0;
endmodule
