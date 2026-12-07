`timescale 1ns/1ps
`include "input_if.sv"
`include "output_if.sv"
`include "rst_if.sv"
`include "sqrt_unit.sv"
`include "sqrt_sva.sv"
`include "sqrt_pkg.sv"

module top;
    import uvm_pkg::*;
    import sqrt_pkg::*;

    logic clk = 0;
    always #5 clk = ~clk;

    rst_if    rif(clk);
    input_if  in(clk, rif.rst);
    output_if out(clk, rif.rst);
    logic [1:0] state;

    sqrt_unit dut(in, out, state);
    sqrt_sva  sva(in, out, state);

    initial begin
        rif.rst = 1;
        repeat (5) @(negedge clk);
        rif.rst = 0;
    end

    initial begin
        uvm_config_db#(virtual input_if)::set(null, "uvm_test_top.env_h.mst.*", "vif", in);
        uvm_config_db#(virtual output_if)::set(null, "uvm_test_top.env_h.slv.*", "vif", out);
        uvm_config_db#(virtual rst_if)::set(null, "uvm_test_top*", "rvif", rif);
        uvm_config_db#(int)::set(null, "*", "recording_detail", 1);
        run_test("full_test");
    end

    initial begin
`ifdef INCA
        $recordvars();
`elsif VCS
        $vcdpluson;
`elsif QUESTA
        $wlfdumpvars();
`else
        $dumpfile("dump.vcd");
        $dumpvars(0, top);
`endif
    end
endmodule
