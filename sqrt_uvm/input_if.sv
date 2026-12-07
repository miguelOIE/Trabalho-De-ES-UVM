interface input_if(input logic clk, input logic rst);
    logic signed [31:0] x;     // radicando, Q16.16 com sinal
    logic        [1:0]  rnd;   // 0=trunca, 1=mais proximo, 2=para cima, 3=reservado
    logic               valid, ready;

    clocking drv_cb @(posedge clk);
        output x, rnd, valid;
        input  ready;
    endclocking

    clocking mon_cb @(posedge clk);
        input rst, x, rnd, valid, ready;
    endclocking

    modport dut(input clk, rst, x, rnd, valid, output ready);
endinterface
