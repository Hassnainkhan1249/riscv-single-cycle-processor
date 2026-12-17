//==============================================================================
// Testbench : tb_imm_gen
// Group : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Checks    : I, S and B immediates (positive and negative) using real
//             instructions from the test program plus extra corner cases.
//==============================================================================
`timescale 1ns/1ps
module tb_imm_gen;
    reg  [31:0] instr = 0;
    wire [31:0] imm;
    integer errors = 0;

    imm_gen dut (.instr(instr), .imm(imm));

    task apply(input [31:0] i, input [31:0] exp, input [8*28-1:0] what);
        begin
            instr = i; #10;
            if (imm !== exp) begin
                $display("FAIL %0s instr=%h imm=%h expected=%h", what, i, imm, exp);
                errors = errors + 1;
            end else $display("PASS %0s instr=%h imm=%h (%0d)", what, i, imm, $signed(imm));
        end
    endtask

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_imm_gen.vcd"); $dumpvars(0, tb_imm_gen);
`endif
        apply(32'h01900313, 32'd25,          "I addi t1,x0,25");
        apply(32'hFFF00293, 32'hFFFFFFFF,    "I addi t0,x0,-1");
        apply(32'h002e1f13, 32'd2,           "I slli t5,t3,2");
        apply(32'h000fa303, 32'd0,           "I lw t1,0(t6)");
        apply(32'h0062a823, 32'd16,          "S sw t1,16(t0)");
        apply(32'hFE62AE23, 32'hFFFFFFFC,    "S sw t1,-4(t0)");
        apply(32'h01de0e63, 32'd28,          "B beq t3,t4,+28");
        apply(32'hfe0004e3, 32'hFFFFFFE8,    "B beq x0,x0,-24");
        apply(32'h00000063, 32'd0,           "B beq x0,x0,0");
        apply(32'h006383b3, 32'd0,           "R add (no imm)");
        if (errors == 0) $display("tb_imm_gen: ALL TESTS PASSED");
        else             $display("tb_imm_gen: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
