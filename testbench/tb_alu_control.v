//==============================================================================
// Testbench : tb_alu_control
// Group : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Checks    : ALUOp 00/01 fixed operations, every R-type funct3/funct7
//             combination and the I-type cases (addi must not become sub,
//             srai vs srli).
//==============================================================================
`timescale 1ns/1ps
module tb_alu_control;
    reg  [1:0] alu_op = 0;
    reg  [2:0] funct3 = 0;
    reg        funct7_5 = 0;
    wire [3:0] alu_ctrl;
    integer errors = 0;

    alu_control dut (.alu_op(alu_op), .funct3(funct3), .funct7_5(funct7_5), .alu_ctrl(alu_ctrl));

    task apply(input [1:0] op, input [2:0] f3, input f7, input [3:0] exp, input [8*6-1:0] name);
        begin
            alu_op = op; funct3 = f3; funct7_5 = f7; #10;
            if (alu_ctrl !== exp) begin
                $display("FAIL %0s ALUOp=%b f3=%b f7=%b ctrl=%b expected=%b", name, op, f3, f7, alu_ctrl, exp);
                errors = errors + 1;
            end else $display("PASS %0s ALUOp=%b f3=%b f7=%b ctrl=%b", name, op, f3, f7, alu_ctrl);
        end
    endtask

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_alu_control.vcd"); $dumpvars(0, tb_alu_control);
`endif
        apply(2'b00, 3'b010, 0, 4'b0010, "lw/sw");
        apply(2'b01, 3'b000, 0, 4'b0110, "beq");
        apply(2'b10, 3'b000, 0, 4'b0010, "add");
        apply(2'b10, 3'b000, 1, 4'b0110, "sub");
        apply(2'b10, 3'b111, 0, 4'b0000, "and");
        apply(2'b10, 3'b110, 0, 4'b0001, "or");
        apply(2'b10, 3'b100, 0, 4'b0011, "xor");
        apply(2'b10, 3'b001, 0, 4'b0100, "sll");
        apply(2'b10, 3'b101, 0, 4'b0101, "srl");
        apply(2'b10, 3'b101, 1, 4'b1000, "sra");
        apply(2'b10, 3'b010, 0, 4'b0111, "slt");
        apply(2'b10, 3'b011, 0, 4'b1001, "sltu");
        apply(2'b11, 3'b000, 1, 4'b0010, "addi-");   // negative imm, still ADD
        apply(2'b11, 3'b001, 0, 4'b0100, "slli");
        apply(2'b11, 3'b101, 1, 4'b1000, "srai");
        if (errors == 0) $display("tb_alu_control: ALL TESTS PASSED");
        else             $display("tb_alu_control: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
