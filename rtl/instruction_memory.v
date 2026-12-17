//==============================================================================
// Module      : instruction_memory
// Project     : 32-bit Single-Cycle RISC-V Processor (CEL-442 DSD Lab CEA)
// Group       : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Description : Read-only instruction memory, 64 words x 32 bits (256 bytes).
//               Byte address from the PC; word index = addr[7:2].
//               Combinational (asynchronous) read, as needed by a
//               single-cycle datapath. Contents are loaded from MEM_FILE
//               (hex, one instruction per line) with $readmemh.
//               Unused locations hold NOP (addi x0, x0, 0 = 0x00000013).
//==============================================================================
`timescale 1ns/1ps
module instruction_memory #(
    parameter DEPTH    = 64,
    parameter MEM_FILE = "program.mem"
) (
    input  wire [31:0] addr,
    output wire [31:0] instr
);
    reg [31:0] mem [0:DEPTH-1];
    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            mem[i] = 32'h0000_0013;          // NOP
        $readmemh(MEM_FILE, mem);
    end

    assign instr = mem[addr[7:2]];
endmodule
