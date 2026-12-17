//==============================================================================
// Module      : program_counter
// Project     : 32-bit Single-Cycle RISC-V Processor (CEL-442 DSD Lab CEA)
// Group       : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Description : 32-bit PC register. Loads pc_next on every rising clock edge.
//               Synchronous active-high reset forces the PC to 0x00000000.
//==============================================================================
`timescale 1ns/1ps
module program_counter (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] pc_next,
    output reg  [31:0] pc
);
    always @(posedge clk) begin
        if (reset)
            pc <= 32'h0000_0000;
        else
            pc <= pc_next;
    end
endmodule
