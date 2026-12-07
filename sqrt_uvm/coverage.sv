`uvm_analysis_imp_decl(_in)
`uvm_analysis_imp_decl(_res)
`uvm_analysis_imp_decl(_bp)

class coverage extends uvm_component;
    `uvm_component_utils(coverage)
    uvm_analysis_imp_in  #(packet_in,  coverage) in_imp;    // entradas aceitas
    uvm_analysis_imp_res #(packet_out, coverage) res_imp;   // esperados conferidos
    uvm_analysis_imp_bp  #(packet_out, coverage) bp_imp;    // saidas observadas

    covergroup cg_in with function sample(int x, bit [1:0] rnd, int gap);
        cp_x: coverpoint x {
            bins zero    = {0};
            bins tiny    = {[1:255]};
            bins frac    = {[256:65535]};
            bins ge_one  = {[65536:32'sh7FFF_FFFE]};
            bins maximum = {32'sh7FFF_FFFF};
            bins neg     = {[32'sh8000_0001:-1]};
            bins minimum = {32'sh8000_0000};
        }
        cp_rnd: coverpoint rnd { bins trunc = {0}; bins near = {1}; bins up = {2}; bins reserved = {3}; }
        cp_gap: coverpoint gap { bins b2b = {0}; bins short_gap = {[1:5]}; bins long_gap = {[6:$]}; }
        x_by_rnd: cross cp_x, cp_rnd;
    endgroup

    // 0 = exato, 1 = inexato arredondado para baixo, 2 = inexato arredondado para cima
    covergroup cg_round with function sample(bit [1:0] rnd, int outcome);
        cp_rnd: coverpoint rnd { bins trunc = {0}; bins near = {1}; bins up = {2}; }
        cp_out: coverpoint outcome { bins exact = {0}; bins down = {1}; bins rup = {2}; }
        rnd_by_out: cross cp_rnd, cp_out {
            ignore_bins trunc_up = binsof(cp_rnd.trunc) && binsof(cp_out.rup);
            ignore_bins up_down  = binsof(cp_rnd.up)    && binsof(cp_out.down);
        }
    endgroup

    covergroup cg_bp with function sample(int stall);
        cp_stall: coverpoint stall {
            bins none = {0}; bins one = {1}; bins few = {[2:9]};
            bins many = {[10:49]}; bins very_long = {[50:$]};
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        in_imp  = new("in_imp", this);
        res_imp = new("res_imp", this);
        bp_imp  = new("bp_imp", this);
        cg_in = new(); cg_round = new(); cg_bp = new();
    endfunction

    function void write_in(packet_in t);
        cg_in.sample(t.x, t.rnd, t.gap);
    endfunction

    function void write_res(packet_out t);
        longint n, r;
        if (t.err) return;
        n = longint'(t.x) * 65536;
        r = longint'(t.root);
        cg_round.sample(t.rnd, !t.inexact ? 0 : (r * r > n ? 2 : 1));
    endfunction

    function void write_bp(packet_out t);
        cg_bp.sample(t.stall);
    endfunction

    virtual function void report_phase(uvm_phase phase);
        `uvm_info("COV", $sformatf("entradas=%.1f%% arredondamento=%.1f%% backpressure=%.1f%%",
                  cg_in.get_coverage(), cg_round.get_coverage(), cg_bp.get_coverage()), UVM_NONE)
    endfunction
endclass
