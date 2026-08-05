// Generated from official riscv-opcodes mask/match data. Do not edit.
module instruction_classifier (
    input logic [31:0] instruction,
    output isa_pkg::instruction_id_t instruction_id,
    output isa_pkg::instruction_format_t instruction_format,
    output logic illegal_instruction
);
    always_comb begin
        instruction_id = isa_pkg::INSN_ILLEGAL;
        instruction_format = isa_pkg::FORMAT_INVALID;
        illegal_instruction = 1'b1;
        if (1'b0) begin end
        else if ((instruction & 32'h0000007f) == 32'h00000037) begin
            instruction_id = isa_pkg::INSN_LUI;
            instruction_format = isa_pkg::FORMAT_U;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000007f) == 32'h00000017) begin
            instruction_id = isa_pkg::INSN_AUIPC;
            instruction_format = isa_pkg::FORMAT_U;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000007f) == 32'h0000006f) begin
            instruction_id = isa_pkg::INSN_JAL;
            instruction_format = isa_pkg::FORMAT_J;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00000067) begin
            instruction_id = isa_pkg::INSN_JALR;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00000063) begin
            instruction_id = isa_pkg::INSN_BEQ;
            instruction_format = isa_pkg::FORMAT_B;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00001063) begin
            instruction_id = isa_pkg::INSN_BNE;
            instruction_format = isa_pkg::FORMAT_B;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00004063) begin
            instruction_id = isa_pkg::INSN_BLT;
            instruction_format = isa_pkg::FORMAT_B;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00005063) begin
            instruction_id = isa_pkg::INSN_BGE;
            instruction_format = isa_pkg::FORMAT_B;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00006063) begin
            instruction_id = isa_pkg::INSN_BLTU;
            instruction_format = isa_pkg::FORMAT_B;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00007063) begin
            instruction_id = isa_pkg::INSN_BGEU;
            instruction_format = isa_pkg::FORMAT_B;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00000003) begin
            instruction_id = isa_pkg::INSN_LB;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00004003) begin
            instruction_id = isa_pkg::INSN_LBU;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00001003) begin
            instruction_id = isa_pkg::INSN_LH;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00005003) begin
            instruction_id = isa_pkg::INSN_LHU;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00002003) begin
            instruction_id = isa_pkg::INSN_LW;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00000023) begin
            instruction_id = isa_pkg::INSN_SB;
            instruction_format = isa_pkg::FORMAT_S;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00001023) begin
            instruction_id = isa_pkg::INSN_SH;
            instruction_format = isa_pkg::FORMAT_S;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00002023) begin
            instruction_id = isa_pkg::INSN_SW;
            instruction_format = isa_pkg::FORMAT_S;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h0000000f) begin
            instruction_id = isa_pkg::INSN_FENCE;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h0000100f) begin
            instruction_id = isa_pkg::INSN_FENCE_I;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hffffffff) == 32'h00000073) begin
            instruction_id = isa_pkg::INSN_ECALL;
            instruction_format = isa_pkg::FORMAT_SYSTEM;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hffffffff) == 32'h00100073) begin
            instruction_id = isa_pkg::INSN_EBREAK;
            instruction_format = isa_pkg::FORMAT_SYSTEM;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00001073) begin
            instruction_id = isa_pkg::INSN_CSRRW;
            instruction_format = isa_pkg::FORMAT_CSR;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00002073) begin
            instruction_id = isa_pkg::INSN_CSRRS;
            instruction_format = isa_pkg::FORMAT_CSR;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00003073) begin
            instruction_id = isa_pkg::INSN_CSRRC;
            instruction_format = isa_pkg::FORMAT_CSR;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00005073) begin
            instruction_id = isa_pkg::INSN_CSRRWI;
            instruction_format = isa_pkg::FORMAT_CSR;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00006073) begin
            instruction_id = isa_pkg::INSN_CSRRSI;
            instruction_format = isa_pkg::FORMAT_CSR;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00007073) begin
            instruction_id = isa_pkg::INSN_CSRRCI;
            instruction_format = isa_pkg::FORMAT_CSR;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00000013) begin
            instruction_id = isa_pkg::INSN_ADDI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00002013) begin
            instruction_id = isa_pkg::INSN_SLTI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00003013) begin
            instruction_id = isa_pkg::INSN_SLTIU;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00004013) begin
            instruction_id = isa_pkg::INSN_XORI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00006013) begin
            instruction_id = isa_pkg::INSN_ORI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'h0000707f) == 32'h00007013) begin
            instruction_id = isa_pkg::INSN_ANDI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h00001013) begin
            instruction_id = isa_pkg::INSN_SLLI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h00005013) begin
            instruction_id = isa_pkg::INSN_SRLI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h40005013) begin
            instruction_id = isa_pkg::INSN_SRAI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h00000033) begin
            instruction_id = isa_pkg::INSN_ADD;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h40000033) begin
            instruction_id = isa_pkg::INSN_SUB;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h00001033) begin
            instruction_id = isa_pkg::INSN_SLL;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h00002033) begin
            instruction_id = isa_pkg::INSN_SLT;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h00003033) begin
            instruction_id = isa_pkg::INSN_SLTU;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h00004033) begin
            instruction_id = isa_pkg::INSN_XOR;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h00005033) begin
            instruction_id = isa_pkg::INSN_SRL;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h40005033) begin
            instruction_id = isa_pkg::INSN_SRA;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h00006033) begin
            instruction_id = isa_pkg::INSN_OR;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h00007033) begin
            instruction_id = isa_pkg::INSN_AND;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h02000033) begin
            instruction_id = isa_pkg::INSN_MUL;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h02001033) begin
            instruction_id = isa_pkg::INSN_MULH;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h02002033) begin
            instruction_id = isa_pkg::INSN_MULHSU;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h02003033) begin
            instruction_id = isa_pkg::INSN_MULHU;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h02004033) begin
            instruction_id = isa_pkg::INSN_DIV;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h02005033) begin
            instruction_id = isa_pkg::INSN_DIVU;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h02006033) begin
            instruction_id = isa_pkg::INSN_REM;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h02007033) begin
            instruction_id = isa_pkg::INSN_REMU;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h20002033) begin
            instruction_id = isa_pkg::INSN_SH1ADD;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h20004033) begin
            instruction_id = isa_pkg::INSN_SH2ADD;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h20006033) begin
            instruction_id = isa_pkg::INSN_SH3ADD;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h40007033) begin
            instruction_id = isa_pkg::INSN_ANDN;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h40006033) begin
            instruction_id = isa_pkg::INSN_ORN;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h40004033) begin
            instruction_id = isa_pkg::INSN_XNOR;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfff0707f) == 32'h60001013) begin
            instruction_id = isa_pkg::INSN_CLZ;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfff0707f) == 32'h60101013) begin
            instruction_id = isa_pkg::INSN_CTZ;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfff0707f) == 32'h60201013) begin
            instruction_id = isa_pkg::INSN_CPOP;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h0a006033) begin
            instruction_id = isa_pkg::INSN_MAX;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h0a007033) begin
            instruction_id = isa_pkg::INSN_MAXU;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h0a004033) begin
            instruction_id = isa_pkg::INSN_MIN;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h0a005033) begin
            instruction_id = isa_pkg::INSN_MINU;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfff0707f) == 32'h60401013) begin
            instruction_id = isa_pkg::INSN_SEXT_B;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfff0707f) == 32'h60501013) begin
            instruction_id = isa_pkg::INSN_SEXT_H;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfff0707f) == 32'h08004033) begin
            instruction_id = isa_pkg::INSN_ZEXT_H;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h60001033) begin
            instruction_id = isa_pkg::INSN_ROL;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h60005033) begin
            instruction_id = isa_pkg::INSN_ROR;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h60005013) begin
            instruction_id = isa_pkg::INSN_RORI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfff0707f) == 32'h28705013) begin
            instruction_id = isa_pkg::INSN_ORC_B;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfff0707f) == 32'h69805013) begin
            instruction_id = isa_pkg::INSN_REV8;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h48001033) begin
            instruction_id = isa_pkg::INSN_BCLR;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h48001013) begin
            instruction_id = isa_pkg::INSN_BCLRI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h48005033) begin
            instruction_id = isa_pkg::INSN_BEXT;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h48005013) begin
            instruction_id = isa_pkg::INSN_BEXTI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h68001033) begin
            instruction_id = isa_pkg::INSN_BINV;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h68001013) begin
            instruction_id = isa_pkg::INSN_BINVI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h28001033) begin
            instruction_id = isa_pkg::INSN_BSET;
            instruction_format = isa_pkg::FORMAT_R;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hfe00707f) == 32'h28001013) begin
            instruction_id = isa_pkg::INSN_BSETI;
            instruction_format = isa_pkg::FORMAT_I;
            illegal_instruction = 1'b0;
        end
        else if ((instruction & 32'hffffffff) == 32'h30200073) begin
            instruction_id = isa_pkg::INSN_MRET;
            instruction_format = isa_pkg::FORMAT_SYSTEM;
            illegal_instruction = 1'b0;
        end
    end
endmodule

