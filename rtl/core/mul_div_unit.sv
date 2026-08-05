// Unité d'exécution de l'extension M.
//
// La multiplication est combinatoire : elle tient dans le cycle unique du
// cœur. La division est séquentielle et gèle le cœur par `busy`, exactement
// comme le fait déjà une requête mémoire en attente.
//
// Pendant toute la durée d'une division, le PC est figé : l'instruction, ses
// opérandes et son opération restent donc présentés à l'identique. L'unité
// s'appuie sur cette stabilité plutôt que de recopier les opérandes, au même
// titre que l'interface mémoire du cœur.
module mul_div_unit (
    input  logic                                clk,
    input  logic                                reset,

    input  logic [cpu_config_pkg::XLEN-1:0]     operand_a,
    input  logic [cpu_config_pkg::XLEN-1:0]     operand_b,
    input  cpu_config_pkg::muldiv_operation_t   operation,

    // Le cœur présente une instruction exécutable ; `retire` indique le cycle
    // où il la termine réellement.
    input  logic                                start,
    input  logic                                retire,

    output logic                                busy,
    output logic [cpu_config_pkg::XLEN-1:0]     result
);

    localparam int unsigned PRODUCT_BITS = 2 * cpu_config_pkg::XLEN;
    localparam int unsigned STEP_COUNTER_BITS = $clog2(cpu_config_pkg::XLEN + 1);

    localparam logic [cpu_config_pkg::XLEN-1:0] ALL_ONES = '1;
    localparam logic [cpu_config_pkg::XLEN-1:0] MOST_NEGATIVE =
        {1'b1, {(cpu_config_pkg::XLEN - 1){1'b0}}};

    logic operation_is_division;
    logic operation_is_signed;

    logic [PRODUCT_BITS-1:0] operand_a_signed;
    logic [PRODUCT_BITS-1:0] operand_b_signed;
    logic [PRODUCT_BITS-1:0] operand_a_unsigned;
    logic [PRODUCT_BITS-1:0] operand_b_unsigned;
    logic [PRODUCT_BITS-1:0] product_signed_signed;
    logic [PRODUCT_BITS-1:0] product_signed_unsigned;
    logic [PRODUCT_BITS-1:0] product_unsigned_unsigned;

    logic dividend_is_negative;
    logic divisor_is_negative;
    logic [cpu_config_pkg::XLEN-1:0] dividend_magnitude;
    logic [cpu_config_pkg::XLEN-1:0] divisor_magnitude;

    logic active;
    logic done;
    logic [STEP_COUNTER_BITS-1:0] remaining_steps;
    logic [cpu_config_pkg::XLEN:0] remainder;
    logic [cpu_config_pkg::XLEN-1:0] quotient;

    logic [cpu_config_pkg::XLEN:0] shifted_remainder;
    logic step_subtracts;

    logic division_by_zero;
    logic division_overflows;
    logic [cpu_config_pkg::XLEN-1:0] quotient_result;
    logic [cpu_config_pkg::XLEN-1:0] remainder_result;

    assign operation_is_division =
        operation == cpu_config_pkg::MULDIV_DIV
        || operation == cpu_config_pkg::MULDIV_DIVU
        || operation == cpu_config_pkg::MULDIV_REM
        || operation == cpu_config_pkg::MULDIV_REMU;

    assign operation_is_signed =
        operation == cpu_config_pkg::MULDIV_DIV
        || operation == cpu_config_pkg::MULDIV_REM;

    /*
     * MULTIPLICATION
     *
     * Les trois combinaisons de signes demandées par l'extension M sont
     * obtenues en étendant les opérandes sur la largeur du produit avant de
     * multiplier : l'opérande non signée est alors positive sur 2*XLEN bits.
     */
    assign operand_a_signed =
        {{cpu_config_pkg::XLEN{operand_a[cpu_config_pkg::XLEN-1]}}, operand_a};
    assign operand_b_signed =
        {{cpu_config_pkg::XLEN{operand_b[cpu_config_pkg::XLEN-1]}}, operand_b};
    assign operand_a_unsigned = {{cpu_config_pkg::XLEN{1'b0}}, operand_a};
    assign operand_b_unsigned = {{cpu_config_pkg::XLEN{1'b0}}, operand_b};

    assign product_signed_signed =
        $signed(operand_a_signed) * $signed(operand_b_signed);
    assign product_signed_unsigned =
        $signed(operand_a_signed) * $signed(operand_b_unsigned);
    assign product_unsigned_unsigned = operand_a_unsigned * operand_b_unsigned;

    /*
     * DIVISION
     *
     * Division restaurante sur les valeurs absolues : une itération par bit du
     * dividende, puis correction des signes au moment de produire le résultat.
     */
    assign dividend_is_negative =
        operation_is_signed && operand_a[cpu_config_pkg::XLEN-1];
    assign divisor_is_negative =
        operation_is_signed && operand_b[cpu_config_pkg::XLEN-1];
    assign dividend_magnitude = dividend_is_negative ? -operand_a : operand_a;
    assign divisor_magnitude = divisor_is_negative ? -operand_b : operand_b;

    // Le reste partiel reste toujours inférieur au diviseur : il tient sur
    // XLEN bits, et le décalage qui introduit le bit suivant du dividende
    // demande un bit de plus.
    assign shifted_remainder = {
        remainder[cpu_config_pkg::XLEN-1:0],
        quotient[cpu_config_pkg::XLEN-1]
    };
    assign step_subtracts = shifted_remainder >= {1'b0, divisor_magnitude};

    always_ff @(posedge clk) begin
        if (reset) begin
            active <= 1'b0;
            done <= 1'b0;
        end else if (done) begin
            if (retire)
                done <= 1'b0;
        end else if (active) begin
            remainder <=
                step_subtracts
                ? shifted_remainder - {1'b0, divisor_magnitude}
                : shifted_remainder;
            quotient <= {quotient[cpu_config_pkg::XLEN-2:0], step_subtracts};
            remaining_steps <= remaining_steps - 1'b1;

            if (remaining_steps == 1) begin
                active <= 1'b0;
                done <= 1'b1;
            end
        end else if (start && operation_is_division) begin
            active <= 1'b1;
            remaining_steps <= STEP_COUNTER_BITS'(cpu_config_pkg::XLEN);
            remainder <= '0;
            quotient <= dividend_magnitude;
        end
    end

    // `start` peut retomber en cours de division, par exemple quand une
    // interruption devient éligible : la division en cours se termine malgré
    // tout, et c'est le cœur qui décidera de retirer ou non l'instruction.
    assign busy = active || (start && operation_is_division && !done);

    /*
     * RÉSULTATS
     *
     * Les deux cas particuliers de l'extension M ne sortent pas de la boucle :
     * ils sont imposés directement, tels que la spécification les tabule.
     */
    assign division_by_zero = operand_b == '0;
    assign division_overflows =
        operation_is_signed
        && operand_a == MOST_NEGATIVE
        && operand_b == ALL_ONES;

    always_comb begin
        if (division_by_zero) begin
            quotient_result = ALL_ONES;
            remainder_result = operand_a;
        end else if (division_overflows) begin
            quotient_result = operand_a;
            remainder_result = '0;
        end else begin
            quotient_result =
                (dividend_is_negative ^ divisor_is_negative)
                ? -quotient
                : quotient;
            remainder_result =
                dividend_is_negative
                ? -remainder[cpu_config_pkg::XLEN-1:0]
                : remainder[cpu_config_pkg::XLEN-1:0];
        end
    end

    always_comb begin
        case (operation)
            cpu_config_pkg::MULDIV_MUL:
                result = product_signed_signed[cpu_config_pkg::XLEN-1:0];
            cpu_config_pkg::MULDIV_MULH:
                result = product_signed_signed[PRODUCT_BITS-1:cpu_config_pkg::XLEN];
            cpu_config_pkg::MULDIV_MULHSU:
                result = product_signed_unsigned[PRODUCT_BITS-1:cpu_config_pkg::XLEN];
            cpu_config_pkg::MULDIV_MULHU:
                result = product_unsigned_unsigned[PRODUCT_BITS-1:cpu_config_pkg::XLEN];
            cpu_config_pkg::MULDIV_DIV,
            cpu_config_pkg::MULDIV_DIVU:
                result = quotient_result;
            cpu_config_pkg::MULDIV_REM,
            cpu_config_pkg::MULDIV_REMU:
                result = remainder_result;
            default:
                result = '0;
        endcase
    end

endmodule
