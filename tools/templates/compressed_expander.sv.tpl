// Generated from config/compressed.toml. Do not edit.
//
// Traduit une instruction compressée en son équivalent pleine largeur. Le
// décodeur du cœur reste ainsi inchangé : il ne voit jamais d'encodage court.
module compressed_expander (
    input  logic [@compressed_bits@-1:0] compressed,
    output logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction,
    output logic illegal_instruction
);
    always_comb begin
        instruction = '0;
        illegal_instruction = 1'b1;
        if (1'b0) begin end
@cases@
    end
endmodule
