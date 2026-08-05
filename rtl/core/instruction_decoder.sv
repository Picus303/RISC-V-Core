// Décodage complet d'une instruction telle que le fetch la présente.
//
// Une instruction compressée est d'abord étendue vers son équivalent pleine
// largeur : tout ce qui suit ne voit donc jamais d'encodage court. Quand la
// configuration n'autorise pas les instructions courtes, l'expanseur n'est pas
// élaboré du tout.
module instruction_decoder (
    input logic [isa_pkg::INSTRUCTION_BITS-1:0] fetched_instruction,
    output logic [6:0] opcode,
    output logic [4:0] rd,
    output logic [2:0] funct3,
    output logic [4:0] rs1,
    output logic [4:0] rs2,
    output logic [6:0] funct7,
    output logic [11:0] csr,
    output logic [cpu_config_pkg::XLEN-1:0] immediate,
    output isa_pkg::instruction_id_t instruction_id,
    output cpu_config_pkg::control_t control,
    output logic illegal_instruction
);
    isa_pkg::instruction_format_t instruction_format;

    // L'instruction effectivement décodée : celle du fetch, ou son expansion.
    logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction;
    logic expansion_illegal;
    logic decoded_illegal;

    generate
        if (isa_pkg::IALIGN_BITS >= isa_pkg::INSTRUCTION_BITS) begin : full_width_only
            assign instruction = fetched_instruction;
            assign expansion_illegal = 1'b0;
        end
        else begin : with_compressed
            logic [isa_pkg::INSTRUCTION_BITS-1:0] expanded;
            logic expander_illegal;
            logic is_compressed;

            assign is_compressed =
                isa_pkg::encoded_length(fetched_instruction)
                != isa_pkg::FULL_INSTRUCTION_LENGTH;

            compressed_expander expander (
                .compressed          (fetched_instruction[isa_pkg::IALIGN_BITS-1:0]),
                .instruction         (expanded),
                .illegal_instruction (expander_illegal)
            );

            assign instruction = is_compressed ? expanded : fetched_instruction;
            assign expansion_illegal = is_compressed && expander_illegal;
        end
    endgenerate

    assign illegal_instruction = decoded_illegal || expansion_illegal;

    instruction_fields fields (
        .instruction (instruction),
        .opcode      (opcode),
        .rd          (rd),
        .funct3      (funct3),
        .rs1         (rs1),
        .rs2         (rs2),
        .funct7      (funct7),
        .csr         (csr)
    );

    instruction_classifier classifier (
        .instruction         (instruction),
        .instruction_id      (instruction_id),
        .instruction_format  (instruction_format),
        .illegal_instruction (decoded_illegal)
    );

    immediate_decoder immediates (
        .instruction        (instruction),
        .instruction_format (instruction_format),
        .immediate          (immediate)
    );

    control_decoder controls (
        .instruction_id (instruction_id),
        .control        (control)
    );

endmodule
