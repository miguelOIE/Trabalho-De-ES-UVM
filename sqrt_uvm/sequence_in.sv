class base_seq extends uvm_sequence #(packet_in);
    `uvm_object_utils(base_seq)
    function new(string name = "base_seq");
        super.new(name);
    endfunction

    task send(int x, bit [1:0] rnd);
        packet_in tr = packet_in::type_id::create("tr");
        start_item(tr);
        if (!tr.randomize() with { x == local::x; rnd == local::rnd; })
            `uvm_fatal("SEQ", "randomize falhou")
        finish_item(tr);
    endtask
endclass

// Casos de borda dirigidos, cada um nos 4 codigos de arredondamento
class edge_seq extends base_seq;
    `uvm_object_utils(edge_seq)
    function new(string name = "edge_seq");
        super.new(name);
    endfunction

    virtual task body();
        int values[$] = '{
            0, 1, 2, 3, 4, 255, 256,
            32'sh0000_4000,   // 0.25
            32'sh0001_0000,   // 1.0
            32'sh0002_0000,   // 2.0
            32'sh0004_0000,   // 4.0
            2147395599, 2147395600, 2147395601,   // 46340^2 e vizinhos
            32'sh7FFF_FFFE, 32'sh7FFF_FFFF,       // maximos
            -1, 32'shFFFF_0000, 32'sh8000_0001, 32'sh8000_0000 };  // negativos
        foreach (values[i])
            for (int m = 0; m < 4; m++)
                send(values[i], m[1:0]);
    endtask
endclass

// Potencias de dois e vizinhas (exercita todos os bits do radicando)
class walking_seq extends base_seq;
    `uvm_object_utils(walking_seq)
    function new(string name = "walking_seq");
        super.new(name);
    endfunction

    virtual task body();
        for (int i = 0; i < 31; i++) begin
            send(32'sd1 <<< i, 2'd1);
            send((32'sd1 <<< i) - 1, 2'd2);
        end
    endtask
endclass

// Fronteiras de arredondamento: k^2-1, k^2 (exato) e k^2+1
class rounding_seq extends base_seq;
    `uvm_object_utils(rounding_seq)
    int n = 60;
    function new(string name = "rounding_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (n) begin
            int k = $urandom_range(46340, 1);
            for (int d = -1; d <= 1; d++)
                for (int m = 0; m < 3; m++)
                    send(k * k + d, m[1:0]);
        end
    endtask
endclass

class random_seq extends base_seq;
    `uvm_object_utils(random_seq)
    int n = 500;
    function new(string name = "random_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (n) begin
            req = packet_in::type_id::create("req");
            start_item(req);
            if (!req.randomize()) `uvm_fatal("SEQ", "randomize falhou")
            finish_item(req);
        end
    endtask
endclass
