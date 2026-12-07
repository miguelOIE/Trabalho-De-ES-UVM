class packet_out extends uvm_sequence_item;
    int unsigned root;
    bit          err, inexact;
    // contexto (preenchido pelo refmod; nao comparado)
    int          x;
    bit [1:0]    rnd;
    int          stall;    // ciclos de backpressure (preenchido pelo monitor)

    `uvm_object_utils_begin(packet_out)
        `uvm_field_int(root,    UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(err,     UVM_ALL_ON)
        `uvm_field_int(inexact, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "packet_out");
        super.new(name);
    endfunction

    function bit same(packet_out o);
        return root == o.root && err == o.err && inexact == o.inexact;
    endfunction

    virtual function string convert2string();
        return $sformatf("root=0x%08h err=%0b inexact=%0b", root, err, inexact);
    endfunction
endclass
