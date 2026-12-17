//==============================================================================
// Testbench : tb_adder
// Group : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Checks    : PC + 4, forward and backward branch targets (PC + imm with a
//             negative imm) and 32-bit wrap-around.
//==============================================================================
`timescale 1ns/1ps
module tb_adder;
    reg  [31:0] a = 0, b = 0;
    wire [31:0] sum;
    integer errors = 0;

    adder dut (.a(a), .b(b), .sum(sum));

    task apply(input [31:0] x, input [31:0] y, input [31:0] exp);
        begin
            a = x; b = y; #10;
            if (sum !== exp) begin
                $display("FAIL %h + %h = %h expected %h", x, y, sum, exp); errors = errors + 1;
            end else $display("PASS %h + %h = %h", x, y, sum);
        end
    endtask

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_adder.vcd"); $dumpvars(0, tb_adder);
`endif
        apply(32'h0000_0000, 32'd4,         32'h0000_0004);  // PC + 4
        apply(32'h0000_0050, 32'd4,         32'h0000_0054);
        apply(32'h0000_0038, 32'd28,        32'h0000_0054);  // beq forward
        apply(32'h0000_0050, 32'hFFFF_FFE8, 32'h0000_0038);  // beq back (-24)
        apply(32'hFFFF_FFFC, 32'd4,         32'h0000_0000);  // wrap-around
        if (errors == 0) $display("tb_adder: ALL TESTS PASSED");
        else             $display("tb_adder: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
