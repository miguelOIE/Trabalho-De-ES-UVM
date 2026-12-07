class env extends uvm_env;
    `uvm_component_utils(env)
    agent      mst;
    agent_out  slv;
    refmod     rfm;
    comparator comp;
    coverage   cov;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mst  = agent::type_id::create("mst", this);
        slv  = agent_out::type_id::create("slv", this);
        rfm  = refmod::type_id::create("rfm", this);
        comp = comparator::type_id::create("comp", this);
        cov  = coverage::type_id::create("cov", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        mst.item_collected_port.connect(rfm.analysis_export);
        mst.item_collected_port.connect(cov.in_imp);
        rfm.out.connect(comp.from_refmod);
        slv.item_collected_port.connect(comp.from_dut);
        slv.item_collected_port.connect(cov.bp_imp);
        comp.checked.connect(cov.res_imp);
    endfunction
endclass
