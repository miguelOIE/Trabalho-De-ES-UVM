interface output_if(input logic clk, input logic rst);
    logic [31:0] root;     // Q16.16
    logic        err;      // entrada fora do dominio
    logic        inexact;  // resultado exigiu arredondamento
    logic        valid, ready;

    clocking drv_cb @(posedge clk);
        output ready;
        input  valid;
    endclocking

    clocking mon_cb @(posedge clk);
        input rst, root, err, inexact, valid, ready;
    endclocking

    modport dut(input clk, rst, ready, output root, err, inexact, valid);
endinterface
