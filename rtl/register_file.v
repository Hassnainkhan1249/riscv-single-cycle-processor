//==============================================================================
// Module      : register_file
// Project     : 32-bit Single-Cycle RISC-V Processor (CEL-442 DSD Lab CEA)
// Group       : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Description : 32 x 32-bit register file (x0..x31).
//               Two combinational read ports (rs1, rs2), one write port.
//               Write happens on the rising clock edge when reg_write = 1.
//               x0 is hard-wired to zero: writes to it are ignored and it
//               always reads as 0.
//==============================================================================
`timescale 1ns/1ps
module register_file (
    input  wire        clk,
    input  wire        reg_write,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,
    input  wire [31:0] write_data,
    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);
    reg [31:0] regs [0:31];
    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] = 32'h0000_0000;
    end

    always @(posedge clk) begin
        if (reg_write && (rd != 5'd0))
            regs[rd] <= write_data;
    end

    assign read_data1 = (rs1 == 5'd0) ? 32'h0000_0000 : regs[rs1];
    assign read_data2 = (rs2 == 5'd0) ? 32'h0000_0000 : regs[rs2];
endmodule
