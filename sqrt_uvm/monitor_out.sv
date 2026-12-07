class monitor_out extends uvm_monitor;
    `uvm_component_utils(monitor_out)
    output_vif vif;
    uvm_analysis_port #(packet_out) item_collected_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_collected_port = new("item_collected_port", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(output_vif)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "output_vif nao configurada")
    endfunction

    // a transacao gravada vai do primeiro valid ate o handshake (mostra o backpressure)
    virtual task run_phase(uvm_phase phase);
        packet_out tr;
        int stall = 0;
        forever begin
            @(vif.mon_cb);
            if (vif.mon_cb.rst !== 0) begin
                if (tr != null) end_tr(tr);
                tr    = null;
                stall = 0;
            end
            else if (vif.mon_cb.valid === 1) begin
                if (tr == null) begin
                    tr = packet_out::type_id::create("tr");   // objeto novo por transacao
                    void'(begin_tr(tr, "monitor_out"));
                end
                if (vif.mon_cb.ready === 1) begin
                    tr.root    = vif.mon_cb.root;
                    tr.err     = vif.mon_cb.err;
                    tr.inexact = vif.mon_cb.inexact;
                    tr.stall   = stall;
                    stall      = 0;
                    end_tr(tr);
                    item_collected_port.write(tr);
                    tr = null;
                end
                else stall++;
            end
        end
    endtask
endclass
