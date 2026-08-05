module pc (
    input  logic                             clk,
    input  logic                             reset,
    input  logic                             enable,
    input  logic                             load_target,
    input  logic [cpu_config_pkg::XLEN-1:0]  target_address,
    // Longueur en octets de l'instruction en cours : le PC séquentiel avance
    // d'exactement cette valeur, et non d'un pas constant.
    input  logic [isa_pkg::INSTRUCTION_LENGTH_BITS-1:0] instruction_length,
    output logic [cpu_config_pkg::XLEN-1:0]  pc_address
);
    logic [cpu_config_pkg::XLEN-1:0] sequential_address;
    logic [cpu_config_pkg::XLEN-1:0] next_address;

    assign sequential_address =
        pc_address
        + {{(cpu_config_pkg::XLEN - isa_pkg::INSTRUCTION_LENGTH_BITS){1'b0}},
           instruction_length};

    mux2 #(
        .WIDTH(cpu_config_pkg::XLEN)
    ) next_pc_selector (
        .a      (sequential_address),
        .b      (target_address),
        .select (load_target),
        .result (next_address)
    );

    register_n #(
        .WIDTH       (cpu_config_pkg::XLEN),
        .RESET_VALUE (cpu_config_pkg::RESET_VECTOR)
    ) pc_register (
        .clk      (clk),
        .reset    (reset),
        .enable   (enable),
        .data_in  (next_address),
        .data_out (pc_address)
    );

endmodule
