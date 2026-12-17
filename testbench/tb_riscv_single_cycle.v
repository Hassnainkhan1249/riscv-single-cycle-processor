//==============================================================================
// Testbench : tb_riscv_single_cycle   (complete processor)
// Group     : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Purpose   : Loads the instructor's array-sum test program (program.mem)
//             into instruction memory, runs the processor and prints a
//             cycle-by-cycle trace: PC, instruction, control signals,
//             register writes and memory writes.
//             At the end it checks the final register file and data memory
//             against the expected results:
//               t2 (x7) = 123 = 25 + 12 + 48 + 7 + 31
//               DMEM[0x00..0x10] = 25, 12, 48, 7, 31
//               PC parked at 0x54 (done: beq x0, x0, done)
//==============================================================================
`timescale 1ns/1ps
module tb_riscv_single_cycle;
    reg clk = 0, reset = 1;
    wire [31:0] pc, instr, alu_result, write_back;
    wire        reg_write, mem_write;
    integer cycle = 0, errors = 0, k;

    riscv_single_cycle #(.MEM_FILE("program.mem")) dut (
        .clk(clk), .reset(reset),
        .pc_out(pc), .instr_out(instr), .alu_result_out(alu_result),
        .write_back_out(write_back), .reg_write_out(reg_write), .mem_write_out(mem_write)
    );

    always #5 clk = ~clk;                       // 10 ns period (100 MHz)

    // ---------------------------------------------------- waveform probes
    // Registers used by the program and the five array words, brought out
    // as plain wires so they can be added to the waveform window.
    wire [31:0] t0_x5  = dut.u_regfile.regs[5];
    wire [31:0] t1_x6  = dut.u_regfile.regs[6];
    wire [31:0] t2_x7  = dut.u_regfile.regs[7];   // running sum
    wire [31:0] t3_x28 = dut.u_regfile.regs[28];  // loop index i
    wire [31:0] t4_x29 = dut.u_regfile.regs[29];  // size = 5
    wire [31:0] t5_x30 = dut.u_regfile.regs[30];  // offset = i*4
    wire [31:0] t6_x31 = dut.u_regfile.regs[31];  // address
    wire [31:0] dmem_0 = dut.u_dmem.mem[0];
    wire [31:0] dmem_1 = dut.u_dmem.mem[1];
    wire [31:0] dmem_2 = dut.u_dmem.mem[2];
    wire [31:0] dmem_3 = dut.u_dmem.mem[3];
    wire [31:0] dmem_4 = dut.u_dmem.mem[4];

    // ---------------------------------------------------- per-cycle trace
    // Sampled just before the rising edge, when all combinational signals
    // of the current instruction are stable.
    always @(negedge clk) begin
        if (!reset) begin
            $write("cyc %2d | PC=%h | IR=%h | RW=%b AS=%b MR=%b MW=%b Br=%b ALUOp=%b ALUc=%b | ALU=%h",
                   cycle, pc, instr, dut.reg_write, dut.alu_src, dut.mem_read, dut.mem_write,
                   dut.branch, dut.alu_op, dut.alu_ctrl, alu_result);
            if (reg_write && dut.rd != 0) $write(" | x%0d <= %0d", dut.rd, $signed(write_back));
            if (mem_write)                $write(" | MEM[%h] <= %0d", alu_result, dut.read_data2);
            if (dut.branch) begin
                if (dut.pc_src) $write(" | branch TAKEN");
                else            $write(" | branch not taken");
            end
            $write("\n");
            cycle = cycle + 1;
        end
    end

    task check_reg(input [4:0] r, input [31:0] exp, input [8*4-1:0] name);
        begin
            if (dut.u_regfile.regs[r] !== exp) begin
                $display("FAIL %0s (x%0d) = %0d, expected %0d", name, r, dut.u_regfile.regs[r], exp);
                errors = errors + 1;
            end else $display("PASS %0s (x%0d) = %0d", name, r, dut.u_regfile.regs[r]);
        end
    endtask

    task check_mem(input [31:0] a, input [31:0] exp);
        begin
            if (dut.u_dmem.mem[a[7:2]] !== exp) begin
                $display("FAIL DMEM[%h] = %0d, expected %0d", a, dut.u_dmem.mem[a[7:2]], exp);
                errors = errors + 1;
            end else $display("PASS DMEM[%h] = %0d", a, dut.u_dmem.mem[a[7:2]]);
        end
    endtask

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_riscv_single_cycle.vcd"); $dumpvars(0, tb_riscv_single_cycle);
`endif
        $display("==== Single-cycle RISC-V: array-sum test program ====");
        #18 reset = 0;                          // reset held for two clock edges
        repeat (55) @(posedge clk);             // program needs 51 cycles
        #2;
        $display("==== Final state check ====");
        check_reg(5'd5,  32'd0,   "t0");
        check_reg(5'd6,  32'd31,  "t1");
        check_reg(5'd7,  32'd123, "t2");
        check_reg(5'd28, 32'd5,   "t3");
        check_reg(5'd29, 32'd5,   "t4");
        check_reg(5'd30, 32'd16,  "t5");
        check_reg(5'd31, 32'd16,  "t6");
        check_mem(32'h00, 32'd25);
        check_mem(32'h04, 32'd12);
        check_mem(32'h08, 32'd48);
        check_mem(32'h0C, 32'd7);
        check_mem(32'h10, 32'd31);
        if (pc !== 32'h54) begin $display("FAIL PC = %h, expected 00000054", pc); errors = errors + 1; end
        else $display("PASS PC parked at done (0x00000054)");
        $display("Sum of array (t2 / x7) = %0d", dut.u_regfile.regs[7]);
        if (errors == 0) $display("tb_riscv_single_cycle: ALL TESTS PASSED");
        else             $display("tb_riscv_single_cycle: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
