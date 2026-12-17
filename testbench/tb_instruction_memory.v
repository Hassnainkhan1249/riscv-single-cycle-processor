//==============================================================================
// Testbench : tb_instruction_memory
// Group : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Checks    : every word of the test program is read back from the correct
//             byte address; an unused location returns NOP (0x00000013).
//==============================================================================
`timescale 1ns/1ps
module tb_instruction_memory;
    reg  [31:0] addr = 0;
    wire [31:0] instr;
    reg  [31:0] expected [0:21];
    integer k, errors = 0;

    instruction_memory #(.MEM_FILE("program.mem")) dut (.addr(addr), .instr(instr));

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_instruction_memory.vcd"); $dumpvars(0, tb_instruction_memory);
`endif
        expected[0]=32'h00000293; expected[1]=32'h01900313; expected[2]=32'h0062a023;
        expected[3]=32'h00c00313; expected[4]=32'h0062a223; expected[5]=32'h03000313;
        expected[6]=32'h0062a423; expected[7]=32'h00700313; expected[8]=32'h0062a623;
        expected[9]=32'h01f00313; expected[10]=32'h0062a823; expected[11]=32'h00000393;
        expected[12]=32'h00000e13; expected[13]=32'h00500e93; expected[14]=32'h01de0e63;
        expected[15]=32'h002e1f13; expected[16]=32'h01e28fb3; expected[17]=32'h000fa303;
        expected[18]=32'h006383b3; expected[19]=32'h001e0e13; expected[20]=32'hfe0004e3;
        expected[21]=32'h00000063;
        for (k = 0; k < 22; k = k + 1) begin
            addr = k * 4; #10;
            if (instr !== expected[k]) begin
                $display("FAIL addr=%h instr=%h expected=%h", addr, instr, expected[k]);
                errors = errors + 1;
            end else
                $display("PASS addr=%h instr=%h", addr, instr);
        end
        addr = 32'h0000_0080; #10;              // beyond the program
        if (instr !== 32'h0000_0013) begin
            $display("FAIL addr=%h instr=%h expected NOP", addr, instr); errors = errors + 1;
        end else $display("PASS addr=%h instr=%h (NOP)", addr, instr);
        if (errors == 0) $display("tb_instruction_memory: ALL TESTS PASSED");
        else             $display("tb_instruction_memory: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
