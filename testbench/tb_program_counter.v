//==============================================================================
// Testbench : tb_program_counter
// Group : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Checks    : reset forces PC = 0; PC loads pc_next on each rising edge;
//             reset in the middle of operation returns PC to 0.
//==============================================================================
`timescale 1ns/1ps
module tb_program_counter;
    reg         clk = 0, reset = 1;
    reg  [31:0] pc_next = 32'h0;
    wire [31:0] pc;
    integer errors = 0;

    program_counter dut (.clk(clk), .reset(reset), .pc_next(pc_next), .pc(pc));

    always #5 clk = ~clk;                       // 10 ns clock

    task check(input [31:0] exp);
        begin
            if (pc !== exp) begin
                $display("FAIL t=%0t  pc=%h expected=%h", $time, pc, exp);
                errors = errors + 1;
            end else
                $display("PASS t=%0t  pc=%h", $time, pc);
        end
    endtask

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_program_counter.vcd"); $dumpvars(0, tb_program_counter);
`endif
        pc_next = 32'h0000_0040;
        @(posedge clk); #1 check(32'h0);        // reset held: PC = 0
        reset = 0;
        pc_next = 32'h0000_0004; @(posedge clk); #1 check(32'h0000_0004);
        pc_next = 32'h0000_0008; @(posedge clk); #1 check(32'h0000_0008);
        pc_next = 32'h0000_000C; @(posedge clk); #1 check(32'h0000_000C);
        pc_next = 32'h0000_0038; @(posedge clk); #1 check(32'h0000_0038); // branch-like jump
        pc_next = 32'h0000_0054; @(posedge clk); #1 check(32'h0000_0054);
        reset = 1; pc_next = 32'h0000_0058;
        @(posedge clk); #1 check(32'h0);        // synchronous reset
        reset = 0; @(posedge clk); #1 check(32'h0000_0058);
        #4;
        if (errors == 0) $display("tb_program_counter: ALL TESTS PASSED");
        else             $display("tb_program_counter: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
