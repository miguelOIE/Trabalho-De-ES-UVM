import "DPI-C" function void sqrt_model(input int x, input int rnd,
                                        output int root, output int err, output int inexact);

class refmod extends uvm_subscriber #(packet_in);
    `uvm_component_utils(refmod)
    uvm_analysis_port #(packet_out) out;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        out = new("out", this);
    endfunction

    virtual function void write(packet_in t);
        int root, err, inexact;
        packet_out e = packet_out::type_id::create("exp");
        sqrt_model(t.x, int'(t.rnd), root, err, inexact);
        e.root    = root;
        e.err     = err[0];
        e.inexact = inexact[0];
        e.x       = t.x;
        e.rnd     = t.rnd;
        out.write(e);
    endfunction
endclass
