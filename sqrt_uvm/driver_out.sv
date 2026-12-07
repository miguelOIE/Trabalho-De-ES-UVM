typedef virtual output_if output_vif;
typedef enum { BP_NONE, BP_RANDOM, BP_STALL } bp_mode_e;

// Gera o sinal ready (consumidor), com diferentes perfis de backpressure
class driver_out extends uvm_component;
    `uvm_component_utils(driver_out)
    output_vif vif;
    bp_mode_e  mode      = BP_RANDOM;
    int        ready_pct = 40;
    int        max_stall = 80;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(output_vif)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "output_vif nao configurada")
    endfunction

    virtual task run_phase(uvm_phase phase);
        bit rdy = 0;
        int cnt = 5;
        vif.drv_cb.ready <= 0;
        forever begin
            @(vif.drv_cb);
            if (vif.rst !== 0) rdy = 0;
            else case (mode)
                BP_NONE:   rdy = 1;
                BP_RANDOM: rdy = ($urandom_range(99) < ready_pct);
                BP_STALL: begin
                    if (rdy && vif.drv_cb.valid === 1) begin   // houve transferencia
                        rdy = 0;
                        cnt = $urandom_range(max_stall, 1);
                    end
                    else if (!rdy && vif.drv_cb.valid === 1) begin
                        if (cnt == 0) rdy = 1;
                        else cnt--;
                    end
                end
            endcase
            vif.drv_cb.ready <= rdy;
        end
    endtask
endclass
