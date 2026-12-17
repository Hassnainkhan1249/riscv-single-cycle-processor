//==============================================================================
// Testbench : tb_register_file
// Group : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Checks    : write on rising edge only when reg_write = 1; two independent
//             read ports; x0 stays 0 even when written; no write when
//             reg_write = 0.
//==============================================================================
`timescale 1ns/1ps
module tb_register_file;
    reg         clk = 0, reg_write = 0;
    reg  [4:0]  rs1 = 0, rs2 = 0, rd = 0;
    reg  [31:0] write_data = 0;
    wire [31:0] read_data1, read_data2;
    integer errors = 0;

    register_file dut (.clk(clk), .reg_write(reg_write), .rs1(rs1), .rs2(rs2),
                       .rd(rd), .write_data(write_data),
                       .read_data1(read_data1), .read_data2(read_data2));

    always #5 clk = ~clk;

    task write_reg(input [4:0] r, input [31:0] d);
        begin
            rd = r; write_data = d; reg_write = 1;
            @(posedge clk); #1 reg_write = 0;
        end
    endtask

    task check(input [31:0] got, input [31:0] exp, input [8*20-1:0] what);
        begin
            if (got !== exp) begin
                $display("FAIL %0s got=%h expected=%h", what, got, exp); errors = errors + 1;
            end else $display("PASS %0s = %h", what, got);
        end
    endtask

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_register_file.vcd"); $dumpvars(0, tb_register_file);
`endif
        #2;
        write_reg(5'd5,  32'h0000_0000);          // t0 = 0
        write_reg(5'd6,  32'h0000_0019);          // t1 = 25
        write_reg(5'd7,  32'h0000_007B);          // t2 = 123
        write_reg(5'd31, 32'hDEAD_BEEF);          // t6
        rs1 = 5'd6; rs2 = 5'd7;  #4;
        check(read_data1, 32'h19, "x6 via port 1");
        check(read_data2, 32'h7B, "x7 via port 2");
        rs1 = 5'd31; rs2 = 5'd5; #4;
        check(read_data1, 32'hDEADBEEF, "x31 via port 1");
        check(read_data2, 32'h0, "x5 via port 2");
        write_reg(5'd0, 32'hFFFF_FFFF);           // attempt to write x0
        rs1 = 5'd0; #4;
        check(read_data1, 32'h0, "x0 after write");
        rd = 5'd6; write_data = 32'h1234_5678; reg_write = 0;   // write disabled
        @(posedge clk); #1 rs1 = 5'd6; #4;
        check(read_data1, 32'h19, "x6 (RegWrite=0)");
        if (errors == 0) $display("tb_register_file: ALL TESTS PASSED");
        else             $display("tb_register_file: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
