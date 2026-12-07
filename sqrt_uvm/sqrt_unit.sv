// DUT: raiz quadrada de numero Q16.16, sequencial (digito a digito, restaurador).
// y_q16 = sqrt(x_q16 * 2^16): radicando de 48 bits, 24 iteracoes.
module sqrt_unit(input_if.dut in, output_if.dut out, output logic [1:0] state);
    localparam logic [1:0] IDLE = 2'd0, CALC = 2'd1, ROUND = 2'd2, SEND = 2'd3;

    logic [47:0] rad;
    logic [27:0] rem, root;
    logic [4:0]  count;
    logic [1:0]  rnd_q;
    logic        bad;

    logic [27:0] rem_shift, trial;
    logic        round_up;

    assign rem_shift = {rem[25:0], rad[47:46]};
    assign trial     = {root[25:0], 2'b01};
    // (root + 0.5)^2 = root^2 + root + 0.25, logo sobe se rem > root (nao ha empate)
    assign round_up  = (rnd_q == 2'd1 && rem > root) || (rnd_q == 2'd2 && rem != 0);

    always_ff @(posedge in.clk)
        if (in.rst) begin
            in.ready    <= 0;
            out.valid   <= 0;
            out.root    <= 'x;
            out.err     <= 'x;
            out.inexact <= 'x;
            state       <= IDLE;
        end
        else case (state)
            IDLE: begin
                if (in.valid && in.ready) begin
                    in.ready <= 0;
                    bad      <= in.x[31] || (in.rnd == 2'd3);
                    rad      <= {in.x, 16'b0};
                    rnd_q    <= in.rnd;
                    rem      <= '0;
                    root     <= '0;
                    count    <= 5'd23;
                    state    <= CALC;
                end
                else in.ready <= 1;
            end

            CALC: begin
                if (rem_shift >= trial) begin
                    rem  <= rem_shift - trial;
                    root <= {root[26:0], 1'b1};
                end
                else begin
                    rem  <= rem_shift;
                    root <= {root[26:0], 1'b0};
                end
                rad <= rad << 2;
                if (count == 0) state <= ROUND;
                else            count <= count - 1'b1;
            end

            ROUND: begin
                out.root    <= bad ? 32'd0 : {4'b0, root} + round_up;
                out.err     <= bad;
                out.inexact <= !bad && (rem != 0);
                out.valid   <= 1;
                state       <= SEND;
            end

            SEND: begin
                if (out.ready) begin
                    out.valid <= 0;
                    in.ready  <= 1;
                    state     <= IDLE;
                end
            end
        endcase
endmodule : sqrt_unit
