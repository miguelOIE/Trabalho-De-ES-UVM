class base_test extends uvm_test;
    `uvm_component_utils(base_test)
    env env_h;
    virtual rst_if rvif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env_h = env::type_id::create("env_h", this);
        if (!uvm_config_db#(virtual rst_if)::get(this, "", "rvif", rvif))
            `uvm_fatal("NOVIF", "rst_if nao configurada")
        uvm_root::get().set_timeout(50ms);
    endfunction

    virtual task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        wait (rvif.rst === 0);
        stimulus();
        drain();
        phase.drop_objection(this);
    endtask

    virtual task stimulus();
    endtask

    // numero de transacoes aleatorias, ajustavel com +NTX=<n>
    function int ntx(int def);
        int v;
        if ($value$plusargs("NTX=%d", v) && v > 0) return v;
        return def;
    endfunction

    task run_seq(base_seq s);
        s.start(env_h.mst.sqr);
        drain();
    endtask

    // espera o ultimo resultado ser conferido
    task drain();
        repeat (3) @(posedge rvif.clk);
        while (env_h.comp.pending() != 0) @(posedge rvif.clk);
        repeat (3) @(posedge rvif.clk);
    endtask

    virtual function void final_phase(uvm_phase phase);
        uvm_report_server s = uvm_report_server::get_server();
        if (s.get_severity_count(UVM_ERROR) + s.get_severity_count(UVM_FATAL) == 0)
            `uvm_info("RESULT", "*** TESTE PASSOU ***", UVM_NONE)
        else
            `uvm_info("RESULT", "*** TESTE FALHOU ***", UVM_NONE)
    endfunction
endclass

class simple_test extends base_test;
    `uvm_component_utils(simple_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task stimulus();
        random_seq s = random_seq::type_id::create("s");
        s.n = ntx(20);
        env_h.slv.drv.mode = BP_NONE;
        run_seq(s);
    endtask
endclass

class edge_test extends base_test;
    `uvm_component_utils(edge_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task stimulus();
        run_seq(edge_seq::type_id::create("edge"));
        run_seq(walking_seq::type_id::create("walk"));
    endtask
endclass

class rounding_test extends base_test;
    `uvm_component_utils(rounding_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task stimulus();
        run_seq(rounding_seq::type_id::create("rounding"));
    endtask
endclass

class random_test extends base_test;
    `uvm_component_utils(random_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task stimulus();
        random_seq s = random_seq::type_id::create("s");
        s.n = ntx(2000);
        run_seq(s);
    endtask
endclass

class backpressure_test extends base_test;
    `uvm_component_utils(backpressure_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task stimulus();
        bp_mode_e modes[3] = '{BP_NONE, BP_RANDOM, BP_STALL};
        foreach (modes[i]) begin
            random_seq s = random_seq::type_id::create("s");
            s.n = ntx(150);
            env_h.slv.drv.mode = modes[i];
            run_seq(s);
        end
        // consumidor muito lento
        begin
            random_seq s = random_seq::type_id::create("slow");
            s.n = ntx(100);
            env_h.slv.drv.mode      = BP_RANDOM;
            env_h.slv.drv.ready_pct = 5;
            run_seq(s);
        end
    endtask
endclass

class reset_test extends base_test;
    `uvm_component_utils(reset_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task stimulus();
        random_seq s = random_seq::type_id::create("s");
        bit done = 0;
        s.n = ntx(200);
        env_h.slv.drv.mode = BP_STALL;
        fork
            begin s.start(env_h.mst.sqr); done = 1; end
            while (!done) begin
                repeat ($urandom_range(150, 5)) @(posedge rvif.clk);
                if (!done) rvif.pulse($urandom_range(4, 1));
            end
        join
    endtask
endclass

// Regressao completa em uma unica simulacao (fecha a cobertura)
class full_test extends base_test;
    `uvm_component_utils(full_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task stimulus();
        random_seq r = random_seq::type_id::create("r");
        random_seq q = random_seq::type_id::create("q");
        env_h.slv.drv.mode = BP_NONE;
        run_seq(edge_seq::type_id::create("edge"));
        env_h.slv.drv.mode = BP_RANDOM;
        run_seq(walking_seq::type_id::create("walk"));
        run_seq(rounding_seq::type_id::create("rounding"));
        r.n = ntx(1000);
        run_seq(r);
        env_h.slv.drv.mode = BP_STALL;
        q.n = ntx(300);
        run_seq(q);
    endtask
endclass
