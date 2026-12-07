typedef virtual input_if input_vif;

class driver extends uvm_driver #(packet_in);
    `uvm_component_utils(driver)
    input_vif vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(input_vif)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "input_vif nao configurada")
    endfunction

    virtual task run_phase(uvm_phase phase);
        vif.drv_cb.valid <= 0;
        forever begin
            seq_item_port.get_next_item(req);
            wait (vif.rst === 0);
            void'(begin_tr(req, "driver"));
            // abandona a transferencia se houver reset
            fork begin
                fork
                    drive_transfer(req);
                    @(posedge vif.rst);
                join_any
                disable fork;
            end join
            if (vif.rst === 1) vif.drv_cb.valid <= 0;
            end_tr(req);
            seq_item_port.item_done();
        end
    endtask

    virtual protected task drive_transfer(packet_in tr);
        @(vif.drv_cb);              // alinha ao clocking block
        repeat (tr.delay) @(vif.drv_cb);
        vif.drv_cb.x     <= tr.x;
        vif.drv_cb.rnd   <= tr.rnd;
        vif.drv_cb.valid <= 1;
        do @(vif.drv_cb); while (vif.drv_cb.ready !== 1);
        vif.drv_cb.valid <= 0;
    endtask
endclass
