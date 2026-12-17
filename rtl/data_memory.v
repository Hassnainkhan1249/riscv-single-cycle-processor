//==============================================================================
// Module      : data_memory
// Project     : 32-bit Single-Cycle RISC-V Processor (CEL-442 DSD Lab CEA)
// Group       : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Description : Data memory, 64 words x 32 bits (256 bytes), word access.
//               Word index = addr[7:2].
//               Write : synchronous, on the rising clock edge when mem_write=1.
//               Read  : combinational when mem_read = 1 (else outputs 0).
//               All locations are cleared to 0 at start of simulation.
//==============================================================================
`timescale 1ns/1ps
module data_memory #(
    parameter DEPTH = 64
) (
    input  wire        clk,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] addr,
    input  wire [31:0] write_data,
    output wire [31:0] read_data
);
    reg [31:0] mem [0:DEPTH-1];
    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            mem[i] = 32'h0000_0000;
    end

    always @(posedge clk) begin
        if (mem_write)
            mem[addr[7:2]] <= write_data;
    end

    assign read_data = mem_read ? mem[addr[7:2]] : 32'h0000_0000;
endmodule
