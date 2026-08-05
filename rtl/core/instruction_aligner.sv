// Reconstitue l'instruction présentée au décodeur à partir de la fenêtre de
// fetch : le mot aligné qui contient le PC, et le mot suivant.
//
// Quand l'alignement impose déjà un mot entier, le PC ne peut désigner que le
// début d'un mot et le module traverse — la logique d'assemblage n'est alors
// même pas élaborée. Dès qu'une parcelle plus courte est autorisée, une
// instruction pleine largeur peut commencer dans la seconde moitié d'un mot et
// se terminer dans le suivant.
//
// PARCEL_BITS reste un paramètre plutôt qu'une lecture directe d'IALIGN : le
// comportement à cheval peut ainsi être éprouvé avant que la configuration du
// cœur ne l'autorise. Le module suppose qu'une instruction tient dans deux
// parcelles, ce qui couvre RV32 avec l'extension C.
module instruction_aligner #(
    parameter int unsigned PARCEL_BITS = isa_pkg::IALIGN_BITS
) (
    input  logic [cpu_config_pkg::XLEN-1:0]      address,

    input  logic [isa_pkg::INSTRUCTION_BITS-1:0] word,
    input  logic                                 word_error,
    input  logic [isa_pkg::INSTRUCTION_BITS-1:0] next_word,
    input  logic                                 next_word_error,

    output logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction,
    output logic                                 error
);

    generate
        if (PARCEL_BITS >= isa_pkg::INSTRUCTION_BITS) begin : whole_word_fetch
            assign instruction = word;
            assign error = word_error;
        end
        else begin : split_word_fetch
            localparam int unsigned PARCEL_BYTES =
                PARCEL_BITS / cpu_config_pkg::BITS_PER_BYTE;
            localparam int unsigned PARCEL_INDEX_BIT = $clog2(PARCEL_BYTES);

            // Vrai quand le PC désigne la seconde parcelle du mot lu.
            logic in_second_parcel;
            logic [PARCEL_BITS-1:0] first_parcel;
            logic [PARCEL_BITS-1:0] second_parcel;
            logic spans_two_parcels;

            assign in_second_parcel = address[PARCEL_INDEX_BIT];

            assign first_parcel =
                in_second_parcel
                ? word[isa_pkg::INSTRUCTION_BITS-1 -: PARCEL_BITS]
                : word[PARCEL_BITS-1:0];

            assign second_parcel =
                in_second_parcel
                ? next_word[PARCEL_BITS-1:0]
                : word[isa_pkg::INSTRUCTION_BITS-1 -: PARCEL_BITS];

            // Même règle que `isa_pkg::encoded_length`, mais exprimée
            // localement : ce module doit rester juste pour son paramètre, et
            // non pour l'IALIGN configuré du cœur.
            assign spans_two_parcels = first_parcel[1:0] == 2'b11;

            assign instruction = {second_parcel, first_parcel};

            // Le mot suivant n'est lu que par une instruction qui déborde
            // réellement : une parcelle courte ne doit pas hériter de sa faute.
            assign error =
                word_error
                || (in_second_parcel && spans_two_parcels && next_word_error);
        end
    endgenerate

endmodule
