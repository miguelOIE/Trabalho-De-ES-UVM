class packet_in extends uvm_sequence_item;
    localparam int INT_MIN = 32'sh8000_0000;
    localparam int INT_MAX = 32'sh7FFF_FFFF;

    rand int       x;
    rand bit [1:0] rnd;
    rand int       delay;   // ciclos ociosos antes de levantar valid
    int            gap;     // preenchido pelo monitor

    constraint c_x {
        x dist { 0 :/ 3, [1:255] :/ 15, [256:65535] :/ 15, [65536:INT_MAX-1] :/ 50,
                 INT_MAX :/ 3, [INT_MIN+1:-1] :/ 12, INT_MIN :/ 2 };
    }
    constraint c_rnd   { rnd dist { [0:2] :/ 95, 3 :/ 5 }; }
    constraint c_delay { delay dist { 0 :/ 50, [1:5] :/ 20, [25:60] :/ 30 }; }

    `uvm_object_utils_begin(packet_in)
        `uvm_field_int(x,     UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(rnd,   UVM_ALL_ON)
        `uvm_field_int(delay, UVM_ALL_ON | UVM_NOCOMPARE | UVM_DEC)
    `uvm_object_utils_end

    function new(string name = "packet_in");
        super.new(name);
    endfunction
endclass
