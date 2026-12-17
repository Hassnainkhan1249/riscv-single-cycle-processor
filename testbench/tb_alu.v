//==============================================================================
// Testbench : tb_alu
// Group : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Checks    : all ten ALU operations, signed/unsigned compare, shifts and
//             the zero flag.
//==============================================================================
`timescale 1ns/1ps
module tb_alu;
    reg  [31:0] a = 0, b = 0;
    reg  [3:0]  alu_ctrl = 0;
    wire [31:0] result;
    wire        zero;
    integer errors = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task apply(input [3:0] op, input [31:0] x, input [31:0] y,
               input [31:0] exp, input expz, input [8*6-1:0] name);
        begin
            alu_ctrl = op; a = x; b = y; #10;
            if (result !== exp || zero !== expz) begin
                $display("FAIL %0s a=%h b=%h result=%h zero=%b expected=%h/%b",
                         name, x, y, result, zero, exp, expz);
                errors = errors + 1;
            end else $display("PASS %0s a=%h b=%h result=%h zero=%b", name, x, y, result, zero);
        end
    endtask

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_alu.vcd"); $dumpvars(0, tb_alu);
`endif
        apply(4'b0010, 32'd25,        32'd12,        32'd37,        0, "ADD");
        apply(4'b0110, 32'd5,         32'd5,         32'd0,         1, "SUB");   // beq equal
        apply(4'b0110, 32'd3,         32'd5,         32'hFFFFFFFE,  0, "SUB");
        apply(4'b0000, 32'hF0F0F0F0,  32'hFF00FF00,  32'hF000F000,  0, "AND");
        apply(4'b0001, 32'hF0F0F0F0,  32'h0F0F0000,  32'hFFFFF0F0,  0, "OR");
        apply(4'b0011, 32'hAAAA5555,  32'hFFFF0000,  32'h55555555,  0, "XOR");
        apply(4'b0100, 32'd3,         32'd2,         32'd12,        0, "SLL");   // i*4
        apply(4'b0101, 32'h80000000,  32'd4,         32'h08000000,  0, "SRL");
        apply(4'b1000, 32'h80000000,  32'd4,         32'hF8000000,  0, "SRA");
        apply(4'b0111, 32'hFFFFFFFF,  32'd1,         32'd1,         0, "SLT");   // -1 < 1
        apply(4'b1001, 32'hFFFFFFFF,  32'd1,         32'd0,         1, "SLTU");  // big > 1
        if (errors == 0) $display("tb_alu: ALL TESTS PASSED");
        else             $display("tb_alu: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
