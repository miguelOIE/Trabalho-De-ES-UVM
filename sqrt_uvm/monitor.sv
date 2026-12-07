class monitor extends uvm_monitor;
    `uvm_component_utils(monitor)
    input_vif vif;
    uvm_analysis_port #(packet_in) item_collected_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_collected_port = new("item_collected_port", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(input_vif)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "input_vif nao configurada")
    endfunction

    virtual task run_phase(uvm_phase phase);
        int gap = 0;
        forever begin
            @(vif.mon_cb);
            if (vif.mon_cb.rst !== 0) gap = 0;
            else if (vif.mon_cb.ready === 1) begin
                if (vif.mon_cb.valid === 1) begin
                    packet_in tr = packet_in::type_id::create("tr");
                    tr.x   = vif.mon_cb.x;
                    tr.rnd = vif.mon_cb.rnd;
                    tr.gap = gap;
                    gap    = 0;
                    void'(begin_tr(tr, "monitor"));
                    item_collected_port.write(tr);
                    end_tr(tr);
                end
                else gap++;
            end
        end
    endtask
endclass
