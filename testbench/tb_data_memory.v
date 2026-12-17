//==============================================================================
// Testbench : tb_data_memory
// Group : Hassnain Khan (01-132232-018), Khurram Ali Khan (01-132232-021)
// Checks    : synchronous write on rising edge, combinational read,
//             output = 0 when MemRead = 0, no write when MemWrite = 0.
//==============================================================================
`timescale 1ns/1ps
module tb_data_memory;
    reg         clk = 0, mem_read = 0, mem_write = 0;
    reg  [31:0] addr = 0, write_data = 0;
    wire [31:0] read_data;
    integer errors = 0;

    data_memory dut (.clk(clk), .mem_read(mem_read), .mem_write(mem_write),
                     .addr(addr), .write_data(write_data), .read_data(read_data));

    always #5 clk = ~clk;

    task store(input [31:0] a, input [31:0] d);
        begin
            addr = a; write_data = d; mem_write = 1;
            @(posedge clk); #1 mem_write = 0;
        end
    endtask

    task load_check(input [31:0] a, input [31:0] exp);
        begin
            addr = a; mem_read = 1; #4;
            if (read_data !== exp) begin
                $display("FAIL load [%h] = %h expected %h", a, read_data, exp); errors = errors + 1;
            end else $display("PASS load [%h] = %0d", a, read_data);
            #5 mem_read = 0;
        end
    endtask

    initial begin
`ifdef DUMP_VCD
        $dumpfile("tb_data_memory.vcd"); $dumpvars(0, tb_data_memory);
`endif
        #2;
        store(32'h00, 32'd25); store(32'h04, 32'd12); store(32'h08, 32'd48);
        store(32'h0C, 32'd7);  store(32'h10, 32'd31);
        load_check(32'h00, 32'd25); load_check(32'h08, 32'd48); load_check(32'h10, 32'd31);
        addr = 32'h04; mem_read = 0; #4;               // read disabled
        if (read_data !== 32'h0) begin $display("FAIL MemRead=0 output %h", read_data); errors = errors + 1; end
        else $display("PASS MemRead=0 -> output 0");
        addr = 32'h04; write_data = 32'hFFFF; mem_write = 0;  // write disabled
        @(posedge clk); #1;
        load_check(32'h04, 32'd12);
        if (errors == 0) $display("tb_data_memory: ALL TESTS PASSED");
        else             $display("tb_data_memory: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
