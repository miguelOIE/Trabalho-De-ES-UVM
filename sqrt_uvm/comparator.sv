`uvm_analysis_imp_decl(_exp)
`uvm_analysis_imp_decl(_act)

class comparator extends uvm_scoreboard;
    `uvm_component_utils(comparator)
    uvm_analysis_imp_exp #(packet_out, comparator) from_refmod;
    uvm_analysis_imp_act #(packet_out, comparator) from_dut;
    uvm_analysis_port #(packet_out) checked;
    virtual rst_if rvif;

    packet_out exp_q[$];
    int m_matches, m_mismatches, m_flushed;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        from_refmod = new("from_refmod", this);
        from_dut    = new("from_dut", this);
        checked     = new("checked", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual rst_if)::get(this, "", "rvif", rvif))
            `uvm_fatal("NOVIF", "rst_if nao configurada")
    endfunction

    // reset descarta operacoes em andamento
    virtual task run_phase(uvm_phase phase);
        forever begin
            @(posedge rvif.rst);
            m_flushed += exp_q.size();
            exp_q.delete();
        end
    endtask

    function void write_exp(packet_out t);
        if (exp_q.size() != 0)
            `uvm_error("SB", "nova entrada aceita antes do resultado anterior")
        exp_q.push_back(t);
    endfunction

    function void write_act(packet_out t);
        packet_out e;
        if (exp_q.size() == 0) begin
            `uvm_error("SB", {"saida sem transacao esperada: ", t.convert2string()})
            m_mismatches++;
            return;
        end
        e = exp_q.pop_front();
        if (t.same(e) && precision_ok(e, t)) begin
            m_matches++;
            `uvm_info("SB", $sformatf("OK x=0x%08h rnd=%0d %s", e.x, e.rnd, t.convert2string()), UVM_HIGH)
        end
        else begin
            m_mismatches++;
            `uvm_error("SB", $sformatf("x=0x%08h rnd=%0d esperado {%s} obtido {%s}",
                       e.x, e.rnd, e.convert2string(), t.convert2string()))
        end
        checked.write(e);
    endfunction

    // Checagem matematica independente do modelo C: erro < 1 LSB (<= 0,5 LSB no modo 1)
    function bit precision_ok(packet_out e, packet_out a);
        real ideal, diff;
        if (e.err) return 1;
        ideal = $sqrt($itor(e.x) * 65536.0);
        diff  = real'(a.root) - ideal;
        case (e.rnd)
            2'd0:    return diff <= 1e-6 && diff > -1.0;
            2'd1:    return diff <= 0.5 + 1e-6 && diff >= -0.5 - 1e-6;
            default: return diff >= -1e-6 && diff < 1.0;
        endcase
    endfunction

    function int pending();
        return exp_q.size();
    endfunction

    virtual function void check_phase(uvm_phase phase);
        super.check_phase(phase);
        if (exp_q.size() != 0) `uvm_error("SB", "resultado esperado que nunca saiu do DUT")
        if (m_matches == 0)    `uvm_error("SB", "nenhuma transacao conferida")
    endfunction

    virtual function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf("matches=%0d mismatches=%0d descartadas_por_reset=%0d",
                  m_matches, m_mismatches, m_flushed), UVM_NONE)
    endfunction
endclass
