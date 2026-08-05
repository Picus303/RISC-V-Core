// Modèle comportemental destiné à la simulation.
// Une cible FPGA/ASIC fournira une autre implémentation de mémoire.
//
// La mémoire est organisée en mots : elle reçoit une adresse d'octet, la
// ramène au mot qui la contient, et expose aussi le mot suivant. C'est cette
// fenêtre de deux mots qui permet au cœur de reconstituer une instruction
// commencée dans la seconde moitié d'un mot.
module instruction_memory_sim #(
    parameter int WORD_COUNT = cpu_config_pkg::INSTRUCTION_WORDS
) (
    input  logic [cpu_config_pkg::XLEN-1:0]      address,
    output logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction,
    output logic                                 error,
    output logic [isa_pkg::INSTRUCTION_BITS-1:0] next_instruction,
    output logic                                 next_error
);

    localparam int INDEX_BITS = (WORD_COUNT <= 1) ? 1 : $clog2(WORD_COUNT);
    localparam int INSTRUCTION_BYTES = isa_pkg::INSTRUCTION_BITS / 8;
    localparam int ADDRESS_SHIFT = $clog2(INSTRUCTION_BYTES);
    localparam logic [cpu_config_pkg::XLEN-1:0] MEMORY_BYTES = WORD_COUNT * INSTRUCTION_BYTES;

    logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction_words [0:WORD_COUNT-1];
    string program_file;
    integer i;

    logic [cpu_config_pkg::XLEN-1:0] word_address;
    logic [cpu_config_pkg::XLEN-1:0] next_word_address;

    initial begin
        for (i = 0; i < WORD_COUNT; i = i + 1)
            instruction_words[i] = '0;

        if ($value$plusargs("PROGRAM=%s", program_file)) begin
            $display("Loading instruction memory from %s", program_file);
            $readmemh(program_file, instruction_words);
        end
        else begin
            $warning("No +PROGRAM=<file.hex> argument supplied; memory remains zeroed");
        end
    end

    assign word_address = {
        address[cpu_config_pkg::XLEN-1:ADDRESS_SHIFT],
        {ADDRESS_SHIFT{1'b0}}
    };
    assign next_word_address = word_address + INSTRUCTION_BYTES;

    always_comb begin
        instruction = '0;
        next_instruction = '0;

        error = word_address >= MEMORY_BYTES;
        next_error = next_word_address >= MEMORY_BYTES;

        if (!error)
            instruction =
                instruction_words[word_address[INDEX_BITS+ADDRESS_SHIFT-1:ADDRESS_SHIFT]];

        if (!next_error)
            next_instruction =
                instruction_words[next_word_address[INDEX_BITS+ADDRESS_SHIFT-1:ADDRESS_SHIFT]];
    end

endmodule
