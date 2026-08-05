// Generated. Do not edit.
package isa_pkg;
    parameter int unsigned INSTRUCTION_BITS = @instruction_bits@;
    parameter int unsigned INSTRUCTION_BYTES = INSTRUCTION_BITS / 8;
    parameter int unsigned IALIGN_BITS = @ialign_bits@;
    parameter int unsigned IALIGN_BYTES = IALIGN_BITS / 8;
    parameter int unsigned INSTRUCTION_LENGTH_BITS = $clog2(INSTRUCTION_BYTES + 1);
    parameter logic [INSTRUCTION_LENGTH_BITS-1:0] FULL_INSTRUCTION_LENGTH =
        INSTRUCTION_LENGTH_BITS'(INSTRUCTION_BYTES);

    // Longueur, en octets, de l'instruction encodée. Une instruction pleine
    // largeur porte 11 dans ses deux bits de poids faible ; toute autre valeur
    // désigne une instruction courte, que seule une extension comme C peut
    // produire. Quand aucune n'est active, la longueur est constante et la
    // condition disparaît à l'élaboration.
    function automatic logic [INSTRUCTION_LENGTH_BITS-1:0] encoded_length(
        input logic [INSTRUCTION_BITS-1:0] instruction
    );
        if (IALIGN_BITS >= INSTRUCTION_BITS)
            encoded_length = FULL_INSTRUCTION_LENGTH;
        else
            encoded_length =
                (instruction[1:0] == 2'b11)
                ? FULL_INSTRUCTION_LENGTH
                : INSTRUCTION_LENGTH_BITS'(IALIGN_BYTES);
    endfunction
    typedef enum logic [@format_width@:0] {
@format_body@
    } instruction_format_t;
    typedef enum logic [@id_width@:0] {
@id_body@
    } instruction_id_t;
endpackage

