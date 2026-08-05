// Unité d'exécution de l'extension B (Zba + Zbb + Zbs).
//
// Elle est purement combinatoire et partage les sélecteurs d'opérandes de
// l'ALU : les formes registre et immédiate d'une même opération n'y sont pas
// distinguées, seule la provenance de `b` change. Les opérations unaires
// ignorent `b`.
module bitmanip_unit (
    input  logic [cpu_config_pkg::XLEN-1:0]     a,
    input  logic [cpu_config_pkg::XLEN-1:0]     b,
    input  cpu_config_pkg::bitmanip_operation_t operation,
    output logic [cpu_config_pkg::XLEN-1:0]     result
);

    localparam int unsigned SHIFT_AMOUNT_BITS = $clog2(cpu_config_pkg::XLEN);
    localparam int unsigned BYTE_COUNT =
        cpu_config_pkg::XLEN / cpu_config_pkg::BITS_PER_BYTE;

    // Zbs et les rotations ne retiennent que les bits utiles de la seconde
    // opérande, qu'elle vienne d'un registre ou de l'immédiat.
    logic [SHIFT_AMOUNT_BITS-1:0] shift_amount;
    logic [SHIFT_AMOUNT_BITS-1:0] opposite_amount;
    logic [cpu_config_pkg::XLEN-1:0] selected_bit;

    assign shift_amount = b[SHIFT_AMOUNT_BITS-1:0];

    // Complément à XLEN, pris modulo XLEN : une rotation nulle donne alors
    // deux décalages nuls, dont la réunion redonne la valeur d'origine.
    assign opposite_amount = -shift_amount;
    assign selected_bit = {{(cpu_config_pkg::XLEN - 1){1'b0}}, 1'b1} << shift_amount;

    function automatic logic [cpu_config_pkg::XLEN-1:0] count_leading_zeros(
        input logic [cpu_config_pkg::XLEN-1:0] value
    );
        // En parcourant du bit de poids faible vers le fort, la dernière
        // affectation retenue correspond au bit à un le plus significatif.
        count_leading_zeros = cpu_config_pkg::XLEN;
        for (int index = 0; index < cpu_config_pkg::XLEN; index++) begin
            if (value[index])
                count_leading_zeros = cpu_config_pkg::XLEN - 1 - index;
        end
    endfunction

    function automatic logic [cpu_config_pkg::XLEN-1:0] count_trailing_zeros(
        input logic [cpu_config_pkg::XLEN-1:0] value
    );
        count_trailing_zeros = cpu_config_pkg::XLEN;
        for (int index = cpu_config_pkg::XLEN - 1; index >= 0; index--) begin
            if (value[index])
                count_trailing_zeros = index;
        end
    endfunction

    function automatic logic [cpu_config_pkg::XLEN-1:0] count_set_bits(
        input logic [cpu_config_pkg::XLEN-1:0] value
    );
        count_set_bits = '0;
        for (int index = 0; index < cpu_config_pkg::XLEN; index++) begin
            if (value[index])
                count_set_bits = count_set_bits + 1;
        end
    endfunction

    function automatic logic [cpu_config_pkg::XLEN-1:0] saturate_bytes(
        input logic [cpu_config_pkg::XLEN-1:0] value
    );
        // Chaque octet non nul devient tout à un.
        for (int index = 0; index < BYTE_COUNT; index++) begin
            saturate_bytes[index*cpu_config_pkg::BITS_PER_BYTE +:
                           cpu_config_pkg::BITS_PER_BYTE] =
                {cpu_config_pkg::BITS_PER_BYTE{
                    |value[index*cpu_config_pkg::BITS_PER_BYTE +:
                           cpu_config_pkg::BITS_PER_BYTE]}};
        end
    endfunction

    function automatic logic [cpu_config_pkg::XLEN-1:0] reverse_bytes(
        input logic [cpu_config_pkg::XLEN-1:0] value
    );
        for (int index = 0; index < BYTE_COUNT; index++) begin
            reverse_bytes[index*cpu_config_pkg::BITS_PER_BYTE +:
                          cpu_config_pkg::BITS_PER_BYTE] =
                value[(BYTE_COUNT - 1 - index)*cpu_config_pkg::BITS_PER_BYTE +:
                      cpu_config_pkg::BITS_PER_BYTE];
        end
    endfunction

    always_comb begin
        case (operation)
            cpu_config_pkg::BITMANIP_SH1ADD: result = (a << 1) + b;
            cpu_config_pkg::BITMANIP_SH2ADD: result = (a << 2) + b;
            cpu_config_pkg::BITMANIP_SH3ADD: result = (a << 3) + b;

            cpu_config_pkg::BITMANIP_ANDN: result = a & ~b;
            cpu_config_pkg::BITMANIP_ORN:  result = a | ~b;
            cpu_config_pkg::BITMANIP_XNOR: result = ~(a ^ b);

            cpu_config_pkg::BITMANIP_CLZ:  result = count_leading_zeros(a);
            cpu_config_pkg::BITMANIP_CTZ:  result = count_trailing_zeros(a);
            cpu_config_pkg::BITMANIP_CPOP: result = count_set_bits(a);

            cpu_config_pkg::BITMANIP_MAX:
                result = ($signed(a) > $signed(b)) ? a : b;
            cpu_config_pkg::BITMANIP_MAXU: result = (a > b) ? a : b;
            cpu_config_pkg::BITMANIP_MIN:
                result = ($signed(a) < $signed(b)) ? a : b;
            cpu_config_pkg::BITMANIP_MINU: result = (a < b) ? a : b;

            cpu_config_pkg::BITMANIP_SEXT_B:
                result = {{(cpu_config_pkg::XLEN - cpu_config_pkg::BITS_PER_BYTE)
                           {a[cpu_config_pkg::BITS_PER_BYTE-1]}},
                          a[cpu_config_pkg::BITS_PER_BYTE-1:0]};
            cpu_config_pkg::BITMANIP_SEXT_H:
                result = {{(cpu_config_pkg::XLEN - cpu_config_pkg::HALF_BITS)
                           {a[cpu_config_pkg::HALF_BITS-1]}},
                          a[cpu_config_pkg::HALF_BITS-1:0]};
            cpu_config_pkg::BITMANIP_ZEXT_H:
                result = {{(cpu_config_pkg::XLEN - cpu_config_pkg::HALF_BITS){1'b0}},
                          a[cpu_config_pkg::HALF_BITS-1:0]};

            cpu_config_pkg::BITMANIP_ROL:
                result = (a << shift_amount) | (a >> opposite_amount);
            cpu_config_pkg::BITMANIP_ROR:
                result = (a >> shift_amount) | (a << opposite_amount);

            cpu_config_pkg::BITMANIP_ORC_B: result = saturate_bytes(a);
            cpu_config_pkg::BITMANIP_REV8:  result = reverse_bytes(a);

            cpu_config_pkg::BITMANIP_BCLR: result = a & ~selected_bit;
            cpu_config_pkg::BITMANIP_BINV: result = a ^ selected_bit;
            cpu_config_pkg::BITMANIP_BSET: result = a | selected_bit;
            cpu_config_pkg::BITMANIP_BEXT: begin
                result = '0;
                result[0] = a[shift_amount];
            end

            default: result = '0;
        endcase
    end

endmodule
