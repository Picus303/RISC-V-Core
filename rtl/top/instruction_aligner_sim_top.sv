// Top de simulation exposant les deux configurations de l'aligneur côte à
// côte : celle du cœur actuel, où une instruction occupe un mot entier, et
// celle qu'une extension à instructions courtes impose. La seconde peut ainsi
// être éprouvée avant d'être activée dans la configuration du cœur.
module instruction_aligner_sim_top (
    input  logic [cpu_config_pkg::XLEN-1:0]      address,
    input  logic [isa_pkg::INSTRUCTION_BITS-1:0] word,
    input  logic                                 word_error,
    input  logic [isa_pkg::INSTRUCTION_BITS-1:0] next_word,
    input  logic                                 next_word_error,

    output logic [isa_pkg::INSTRUCTION_BITS-1:0] whole_word_instruction,
    output logic                                 whole_word_error,

    output logic [isa_pkg::INSTRUCTION_BITS-1:0] split_word_instruction,
    output logic                                 split_word_error
);

    localparam int unsigned SHORT_PARCEL_BITS = 16;

    instruction_aligner #(
        .PARCEL_BITS (isa_pkg::INSTRUCTION_BITS)
    ) whole_word (
        .address         (address),
        .word            (word),
        .word_error      (word_error),
        .next_word       (next_word),
        .next_word_error (next_word_error),
        .instruction     (whole_word_instruction),
        .error           (whole_word_error)
    );

    instruction_aligner #(
        .PARCEL_BITS (SHORT_PARCEL_BITS)
    ) split_word (
        .address         (address),
        .word            (word),
        .word_error      (word_error),
        .next_word       (next_word),
        .next_word_error (next_word_error),
        .instruction     (split_word_instruction),
        .error           (split_word_error)
    );

endmodule
