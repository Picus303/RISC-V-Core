// Generated. Do not edit.
package isa_pkg;
    parameter int unsigned INSTRUCTION_BITS = 32;
    parameter int unsigned INSTRUCTION_BYTES = INSTRUCTION_BITS / 8;
    parameter int unsigned IALIGN_BITS = 16;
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
    typedef enum logic [3:0] {
        FORMAT_INVALID = 4'd0,
        FORMAT_R = 4'd1,
        FORMAT_I = 4'd2,
        FORMAT_S = 4'd3,
        FORMAT_B = 4'd4,
        FORMAT_U = 4'd5,
        FORMAT_J = 4'd6,
        FORMAT_CSR = 4'd7,
        FORMAT_SYSTEM = 4'd8
    } instruction_format_t;
    typedef enum logic [6:0] {
        INSN_ILLEGAL = 7'd0,
        INSN_LUI = 7'd1,
        INSN_AUIPC = 7'd2,
        INSN_JAL = 7'd3,
        INSN_JALR = 7'd4,
        INSN_BEQ = 7'd5,
        INSN_BNE = 7'd6,
        INSN_BLT = 7'd7,
        INSN_BGE = 7'd8,
        INSN_BLTU = 7'd9,
        INSN_BGEU = 7'd10,
        INSN_LB = 7'd11,
        INSN_LBU = 7'd12,
        INSN_LH = 7'd13,
        INSN_LHU = 7'd14,
        INSN_LW = 7'd15,
        INSN_SB = 7'd16,
        INSN_SH = 7'd17,
        INSN_SW = 7'd18,
        INSN_FENCE = 7'd19,
        INSN_FENCE_I = 7'd20,
        INSN_ECALL = 7'd21,
        INSN_EBREAK = 7'd22,
        INSN_CSRRW = 7'd23,
        INSN_CSRRS = 7'd24,
        INSN_CSRRC = 7'd25,
        INSN_CSRRWI = 7'd26,
        INSN_CSRRSI = 7'd27,
        INSN_CSRRCI = 7'd28,
        INSN_ADDI = 7'd29,
        INSN_SLTI = 7'd30,
        INSN_SLTIU = 7'd31,
        INSN_XORI = 7'd32,
        INSN_ORI = 7'd33,
        INSN_ANDI = 7'd34,
        INSN_SLLI = 7'd35,
        INSN_SRLI = 7'd36,
        INSN_SRAI = 7'd37,
        INSN_ADD = 7'd38,
        INSN_SUB = 7'd39,
        INSN_SLL = 7'd40,
        INSN_SLT = 7'd41,
        INSN_SLTU = 7'd42,
        INSN_XOR = 7'd43,
        INSN_SRL = 7'd44,
        INSN_SRA = 7'd45,
        INSN_OR = 7'd46,
        INSN_AND = 7'd47,
        INSN_MUL = 7'd48,
        INSN_MULH = 7'd49,
        INSN_MULHSU = 7'd50,
        INSN_MULHU = 7'd51,
        INSN_DIV = 7'd52,
        INSN_DIVU = 7'd53,
        INSN_REM = 7'd54,
        INSN_REMU = 7'd55,
        INSN_SH1ADD = 7'd56,
        INSN_SH2ADD = 7'd57,
        INSN_SH3ADD = 7'd58,
        INSN_ANDN = 7'd59,
        INSN_ORN = 7'd60,
        INSN_XNOR = 7'd61,
        INSN_CLZ = 7'd62,
        INSN_CTZ = 7'd63,
        INSN_CPOP = 7'd64,
        INSN_MAX = 7'd65,
        INSN_MAXU = 7'd66,
        INSN_MIN = 7'd67,
        INSN_MINU = 7'd68,
        INSN_SEXT_B = 7'd69,
        INSN_SEXT_H = 7'd70,
        INSN_ZEXT_H = 7'd71,
        INSN_ROL = 7'd72,
        INSN_ROR = 7'd73,
        INSN_RORI = 7'd74,
        INSN_ORC_B = 7'd75,
        INSN_REV8 = 7'd76,
        INSN_BCLR = 7'd77,
        INSN_BCLRI = 7'd78,
        INSN_BEXT = 7'd79,
        INSN_BEXTI = 7'd80,
        INSN_BINV = 7'd81,
        INSN_BINVI = 7'd82,
        INSN_BSET = 7'd83,
        INSN_BSETI = 7'd84,
        INSN_MRET = 7'd85
    } instruction_id_t;
endpackage

