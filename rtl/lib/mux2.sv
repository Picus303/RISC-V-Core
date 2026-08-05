module mux2 #(
    parameter int WIDTH = 32
) (
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic             select,
    output logic [WIDTH-1:0] result
);

    always_comb begin
        if (select)
            result = b;
        else
            result = a;
    end

endmodule
