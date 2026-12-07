// Assercoes de protocolo e temporizacao
module sqrt_sva(input_if in, output_if out, input logic [1:0] state);
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    A_RESET: assert property (@(posedge in.clk)
        in.rst |=> !in.ready && !out.valid && state == 2'd0)
        else `uvm_error("SVA", "A_RESET falhou")

    A_IN_HOLD: assert property (@(posedge in.clk)
        disable iff (in.rst) in.valid && !in.ready |=> in.valid && $stable(in.x) && $stable(in.rnd))
        else `uvm_error("SVA", "A_IN_HOLD falhou")

    A_OUT_HOLD: assert property (@(posedge in.clk)
        disable iff (in.rst) out.valid && !out.ready |=> out.valid && $stable(out.root) && $stable(out.err) && $stable(out.inexact))
        else `uvm_error("SVA", "A_OUT_HOLD falhou")

    A_OUT_DROP: assert property (@(posedge in.clk)
        disable iff (in.rst) out.valid && out.ready |=> !out.valid)
        else `uvm_error("SVA", "A_OUT_DROP falhou")

    A_BUSY: assert property (@(posedge in.clk)
        disable iff (in.rst) out.valid |-> !in.ready)
        else `uvm_error("SVA", "A_BUSY falhou")

    A_LATENCY: assert property (@(posedge in.clk)
        disable iff (in.rst) in.valid && in.ready |=> (!out.valid && !in.ready)[*25] ##1 out.valid)
        else `uvm_error("SVA", "A_LATENCY falhou")

    A_KNOWN: assert property (@(posedge in.clk)
        disable iff (in.rst) out.valid |-> !$isunknown({out.root, out.err, out.inexact}))
        else `uvm_error("SVA", "A_KNOWN falhou")

    A_ERR_VALUE: assert property (@(posedge in.clk)
        disable iff (in.rst) out.valid && out.err |-> out.root == 0 && !out.inexact)
        else `uvm_error("SVA", "A_ERR_VALUE falhou")

    C_RST_CALC:  cover property (@(posedge in.clk) $rose(in.rst) && state == 2'd1);
    C_RST_SEND:  cover property (@(posedge in.clk) $rose(in.rst) && state == 2'd3);
    C_LONG_BP:   cover property (@(posedge in.clk) (out.valid && !out.ready)[*30]);

endmodule
