// Generated from config/microarchitecture.toml. Do not edit.
module control_decoder (
    input  isa_pkg::instruction_id_t instruction_id,
    output cpu_config_pkg::control_t control
);
    always_comb begin
        control.alu_operation = cpu_config_pkg::ALU_ADD;
        control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
        control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
        control.writeback = cpu_config_pkg::WRITEBACK_ALU;
        control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
        control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
        control.branch = cpu_config_pkg::BRANCH_NONE;
        control.memory_operation = cpu_config_pkg::MEMORY_NONE;
        control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
        control.system_operation = cpu_config_pkg::SYSTEM_NONE;
        control.csr_operation = cpu_config_pkg::CSR_NONE;
        control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
        control.register_write = 1'b0;
        control.load_unsigned = 1'b0;
        case (instruction_id)
            isa_pkg::INSN_LUI: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_ZERO;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_AUIPC: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_PC;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_JAL: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_PC;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_LINK;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_ALWAYS;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_JALR: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_LINK;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_JALR;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BEQ: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_PC;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_EQ;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BNE: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_PC;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BLT: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_PC;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_LT;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BGE: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_PC;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_GE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BLTU: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_PC;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_LTU;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BGEU: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_PC;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_GEU;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_LB: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_MEMORY;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_LOAD;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_BYTE;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_LBU: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_MEMORY;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_LOAD;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_BYTE;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b1;
            end
            isa_pkg::INSN_LH: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_MEMORY;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_LOAD;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_HALF;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_LHU: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_MEMORY;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_LOAD;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_HALF;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b1;
            end
            isa_pkg::INSN_LW: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_MEMORY;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_LOAD;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SB: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_STORE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_BYTE;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SH: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_STORE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_HALF;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SW: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_STORE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_FENCE: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_FENCE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_FENCE_I: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_FENCE_I;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ECALL: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_ECALL;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_EBREAK: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_EBREAK;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_CSRRW: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_CSR;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_WRITE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_CSRRS: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_CSR;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_SET;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_CSRRC: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_CSR;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_CLEAR;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_CSRRWI: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_CSR;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_WRITE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_IMMEDIATE;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_CSRRSI: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_CSR;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_SET;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_IMMEDIATE;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_CSRRCI: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_CSR;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_CLEAR;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_IMMEDIATE;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ADDI: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SLTI: begin
                control.alu_operation = cpu_config_pkg::ALU_SLT;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SLTIU: begin
                control.alu_operation = cpu_config_pkg::ALU_SLTU;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_XORI: begin
                control.alu_operation = cpu_config_pkg::ALU_XOR;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ORI: begin
                control.alu_operation = cpu_config_pkg::ALU_OR;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ANDI: begin
                control.alu_operation = cpu_config_pkg::ALU_AND;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SLLI: begin
                control.alu_operation = cpu_config_pkg::ALU_SLL;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SRLI: begin
                control.alu_operation = cpu_config_pkg::ALU_SRL;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SRAI: begin
                control.alu_operation = cpu_config_pkg::ALU_SRA;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ADD: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SUB: begin
                control.alu_operation = cpu_config_pkg::ALU_SUB;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SLL: begin
                control.alu_operation = cpu_config_pkg::ALU_SLL;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SLT: begin
                control.alu_operation = cpu_config_pkg::ALU_SLT;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SLTU: begin
                control.alu_operation = cpu_config_pkg::ALU_SLTU;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_XOR: begin
                control.alu_operation = cpu_config_pkg::ALU_XOR;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SRL: begin
                control.alu_operation = cpu_config_pkg::ALU_SRL;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SRA: begin
                control.alu_operation = cpu_config_pkg::ALU_SRA;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_OR: begin
                control.alu_operation = cpu_config_pkg::ALU_OR;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_AND: begin
                control.alu_operation = cpu_config_pkg::ALU_AND;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_MUL: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_MULDIV;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_MUL;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_MULH: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_MULDIV;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_MULH;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_MULHSU: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_MULDIV;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_MULHSU;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_MULHU: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_MULDIV;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_MULHU;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_DIV: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_MULDIV;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_DIV;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_DIVU: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_MULDIV;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_DIVU;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_REM: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_MULDIV;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_REM;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_REMU: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_MULDIV;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_REMU;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SH1ADD: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_SH1ADD;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SH2ADD: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_SH2ADD;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SH3ADD: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_SH3ADD;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ANDN: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_ANDN;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ORN: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_ORN;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_XNOR: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_XNOR;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_CLZ: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_CLZ;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_CTZ: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_CTZ;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_CPOP: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_CPOP;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_MAX: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_MAX;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_MAXU: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_MAXU;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_MIN: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_MIN;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_MINU: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_MINU;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SEXT_B: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_SEXT_B;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_SEXT_H: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_SEXT_H;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ZEXT_H: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_ZEXT_H;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ROL: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_ROL;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ROR: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_ROR;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_RORI: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_ROR;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_ORC_B: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_ORC_B;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_REV8: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_REV8;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BCLR: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_BCLR;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BCLRI: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_BCLR;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BEXT: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_BEXT;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BEXTI: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_BEXT;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BINV: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_BINV;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BINVI: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_BINV;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BSET: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_BSET;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_BSETI: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_IMMEDIATE;
                control.writeback = cpu_config_pkg::WRITEBACK_BITMANIP;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_BSET;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_NONE;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b1;
                control.load_unsigned = 1'b0;
            end
            isa_pkg::INSN_MRET: begin
                control.alu_operation = cpu_config_pkg::ALU_ADD;
                control.operand_a = cpu_config_pkg::OPERAND_A_RS1;
                control.operand_b = cpu_config_pkg::OPERAND_B_RS2;
                control.writeback = cpu_config_pkg::WRITEBACK_ALU;
                control.bitmanip_operation = cpu_config_pkg::BITMANIP_NONE;
                control.muldiv_operation = cpu_config_pkg::MULDIV_NONE;
                control.branch = cpu_config_pkg::BRANCH_NONE;
                control.memory_operation = cpu_config_pkg::MEMORY_NONE;
                control.memory_size = cpu_config_pkg::MEMORY_SIZE_WORD;
                control.system_operation = cpu_config_pkg::SYSTEM_MRET;
                control.csr_operation = cpu_config_pkg::CSR_NONE;
                control.csr_source = cpu_config_pkg::CSR_SOURCE_RS1;
                control.register_write = 1'b0;
                control.load_unsigned = 1'b0;
            end
            default: begin end
        endcase
    end
endmodule
