// Partie réutilisable du fetch : elle gère le PC, réassemble l'instruction à
// partir de la fenêtre fournie par la mémoire, et annonce sa longueur.
module fetch_unit (
    input  logic                                    clk,
    input  logic                                    reset,
    input  logic                                    enable,
    input  logic                                    load_target,
    input  logic [cpu_config_pkg::XLEN-1:0]         target_address,

    // Fenêtre de fetch : le mot aligné qui contient le PC, et le suivant.
    input  logic [isa_pkg::INSTRUCTION_BITS-1:0]    instruction_word,
    input  logic                                    instruction_word_error,
    input  logic [isa_pkg::INSTRUCTION_BITS-1:0]    next_instruction_word,
    input  logic                                    next_instruction_word_error,

    output logic [cpu_config_pkg::XLEN-1:0]         instruction_address,
    output logic [isa_pkg::INSTRUCTION_BITS-1:0]    instruction,
    output logic [isa_pkg::INSTRUCTION_LENGTH_BITS-1:0] instruction_length,
    output logic                                    instruction_error
);

    assign instruction_length = isa_pkg::encoded_length(instruction);

    instruction_aligner aligner (
        .address         (instruction_address),
        .word            (instruction_word),
        .word_error      (instruction_word_error),
        .next_word       (next_instruction_word),
        .next_word_error (next_instruction_word_error),
        .instruction     (instruction),
        .error           (instruction_error)
    );

    pc pc_instance (
        .clk                (clk),
        .reset              (reset),
        .enable             (enable),
        .load_target        (load_target),
        .target_address     (target_address),
        .instruction_length (instruction_length),
        .pc_address         (instruction_address)
    );

endmodule
