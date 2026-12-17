//==============================================================================
// Testbench : tb_mux2
// Group : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Checks    : out follows in0 when sel = 0 and in1 when sel = 1, including
//             when the inputs change while sel is held.
//==============================================================================
`timescale 1ns/1ps
module tb_mux2;
    reg  [31:0] in0 = 0, in1 = 0;
    reg         sel = 0;
    wire [31:0] out;
    integer errors = 0;

    mux2 #(.WIDTH(32)) dut (.in0(in0), .in1(in1), .sel(sel), .out(out));

    task apply(input [31:0] a, input [31:0] b, input s);
        begin
            in0 = a; in1 = b; sel = s; #10;
            if (out !== (s ? b : a)) begin
                $display("FAIL sel=%b in0=%h in1=%h out=%h", s, a, b, out); errors = errors + 1;
            end else $display("PASS sel=%b in0=%h in1=%h out=%h", s, a, b, out);
        end
    endtask

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_mux2.vcd"); $dumpvars(0, tb_mux2);
`endif
        apply(32'h0000_003C, 32'h0000_0054, 0);   // PC+4 chosen
        apply(32'h0000_003C, 32'h0000_0054, 1);   // branch target chosen
        apply(32'h0000_0019, 32'h0000_0010, 0);   // rs2 data
        apply(32'h0000_0019, 32'h0000_0010, 1);   // immediate
        apply(32'hAAAA_AAAA, 32'h5555_5555, 1);
        apply(32'hAAAA_AAAA, 32'h5555_5555, 0);
        if (errors == 0) $display("tb_mux2: ALL TESTS PASSED");
        else             $display("tb_mux2: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
