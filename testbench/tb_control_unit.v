//==============================================================================
// Testbench : tb_control_unit
// Group : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Checks    : control signals for every supported opcode and an
//             unsupported opcode (all signals must be 0).
//             Packed order: {RegWrite, ALUSrc, MemtoReg, MemRead, MemWrite,
//                            Branch, ALUOp[1:0]}
//==============================================================================
`timescale 1ns/1ps
module tb_control_unit;
    reg  [6:0] opcode = 0;
    wire       reg_write, alu_src, mem_to_reg, mem_read, mem_write, branch;
    wire [1:0] alu_op;
    wire [7:0] ctrl = {reg_write, alu_src, mem_to_reg, mem_read, mem_write, branch, alu_op};
    integer errors = 0;

    control_unit dut (.opcode(opcode), .reg_write(reg_write), .alu_src(alu_src),
                      .mem_to_reg(mem_to_reg), .mem_read(mem_read),
                      .mem_write(mem_write), .branch(branch), .alu_op(alu_op));

    task apply(input [6:0] op, input [7:0] exp, input [8*8-1:0] name);
        begin
            opcode = op; #10;
            if (ctrl !== exp) begin
                $display("FAIL %0s opcode=%b ctrl=%b expected=%b", name, op, ctrl, exp);
                errors = errors + 1;
            end else $display("PASS %0s opcode=%b ctrl=%b", name, op, ctrl);
        end
    endtask

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_control_unit.vcd"); $dumpvars(0, tb_control_unit);
`endif
        apply(7'b0110011, 8'b1_0_0_0_0_0_10, "R-type");
        apply(7'b0010011, 8'b1_1_0_0_0_0_11, "I-ALU");
        apply(7'b0000011, 8'b1_1_1_1_0_0_00, "lw");
        apply(7'b0100011, 8'b0_1_0_0_1_0_00, "sw");
        apply(7'b1100011, 8'b0_0_0_0_0_1_01, "branch");
        apply(7'b1101111, 8'b0_0_0_0_0_0_00, "unsupp.");
        if (errors == 0) $display("tb_control_unit: ALL TESTS PASSED");
        else             $display("tb_control_unit: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
