interface rst_if(input logic clk);
    logic rst;

    // Reset sincrono, alterado na borda de descida para evitar corridas
    task automatic pulse(int cycles);
        @(negedge clk) rst = 1;
        repeat (cycles) @(negedge clk);
        rst = 0;
    endtask
endinterface
